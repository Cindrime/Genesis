import Combine
import Foundation
import StoreKit

/// StoreKit owns the permanent purchases. No entitlement or receipt enters the
/// life archive. A new game cannot revoke an unlock and a save cannot grant one.
@MainActor final class NurseryStore: ObservableObject {
  static let aurora = "it.cindrime.genesis.mantle.aurora"
  static let catalog = Set(Culture.allCases.map(\.sku) + [aurora])
  static var enabled: Bool {
    #if GENESIS_LIVE_STORE
      return true
    #elseif targetEnvironment(simulator)
      return ProcessInfo.processInfo.arguments.contains("--local-cultures")
    #else
      return false
    #endif
  }
  @Published private(set) var products: [String: Product] = [:]
  @Published private(set) var unlocked: Set<String> = []
  @Published private(set) var busy = false
  // Transactions may complete while a different card is on screen.
  // Keep global catalog and restore messages independent of the last purchase.
  private struct Notice {
    let message: String
    var product: String? = nil
    var pending = false
  }
  @Published private var notice = Notice(message: "")
  func message(for id: String) -> String {
    notice.product == nil || notice.product == id ? notice.message : ""
  }
  func awaitingApproval(_ id: String) -> Bool {
    notice.pending && notice.product == id && !unlocked.contains(id)
  }
  @Published var equipped = UserDefaults.standard.bool(forKey: "mantleAurora") {
    didSet { UserDefaults.standard.set(equipped, forKey: "mantleAurora") }
  }
  @Published var preview = false
  var glow: Bool { preview || (equipped && unlocked.contains(Self.aurora)) }
  var cultures: Set<Culture> { Set(Culture.allCases.filter { unlocked.contains($0.sku) }) }
  private var scanning = false
  private var scanQueue = [CheckedContinuation<Void, Never>]()

  private func recognized(_ t: Transaction) -> Bool {
    t.productType == .nonConsumable && Self.catalog.contains(t.productID)
  }

  @discardableResult
  func reconcile() async -> Bool {
    guard Self.enabled, !Task.isCancelled else { return false }
    if scanning {
      await withCheckedContinuation { scanQueue.append($0) }
    }
    scanning = true
    defer {
      if scanQueue.isEmpty { scanning = false } else { scanQueue.removeFirst().resume() }
    }
    guard !Task.isCancelled else { return false }
    var access = Set<String>()
    for await result in Transaction.currentEntitlements {
      guard case .verified(let t) = result, recognized(t), t.revocationDate == nil else { continue }
      access.insert(t.productID)
    }
    guard !Task.isCancelled else { return false }
    unlocked = access
    return true
  }
  private func watchUpdates() async {
    for await update in Transaction.updates {
      if Task.isCancelled { break }
      await accept(update)
    }
  }
  func listen() async {
    guard Self.enabled else { return }
    async let listener: Void = watchUpdates()
    await reconcile()
    for await purchase in Transaction.unfinished {
      if Task.isCancelled { break }
      await accept(purchase)
    }
    await listener
  }
  private func accept(_ result: VerificationResult<Transaction>) async {
    guard case .verified(let transaction) = result else {
      notice = Notice(message: "Verifica Apple non riuscita. Riprova il ripristino.")
      return
    }
    guard recognized(transaction) else { return }
    // Serialize refreshes with restore operations and only finish after
    // observing a full authoritative scan. A refund may precede a repurchase.
    guard await reconcile() else { return }
    if transaction.revocationDate != nil {
      if !unlocked.contains(transaction.productID) {
        notice = Notice(message: "Acquisto revocato.", product: transaction.productID)
      }
    } else {
      guard unlocked.contains(transaction.productID) else {
        notice = Notice(
          message: "Conferma in corso. Controlla il ripristino.", product: transaction.productID)
        return
      }
      notice = Notice(message: "Acquisto verificato.", product: transaction.productID)
    }
    await transaction.finish()
  }

  func load() async {
    guard Self.enabled, !busy else { return }
    busy = true
    defer { busy = false }
    await reconcile()
    do {
      let list = try await Product.products(for: Self.catalog)
      products = Dictionary(
        uniqueKeysWithValues:
          list.filter { $0.type == .nonConsumable }.map { ($0.id, $0) })
      notice = Notice(
        message: products.count == Self.catalog.count ? "" : "Alcuni articoli non sono disponibili."
      )
    } catch { notice = Notice(message: "Catalogo offline. Le prove gratuite restano disponibili.") }
  }

  func buy(_ id: String) async {
    guard Self.enabled, !busy, !awaitingApproval(id), !unlocked.contains(id),
      let product = products[id]
    else { return }
    busy = true
    defer { busy = false }
    do {
      switch try await product.purchase() {
      case .success(let result): await accept(result)
      case .pending:
        if !unlocked.contains(id) {
          notice = Notice(message: "In attesa di autorizzazione.", product: id, pending: true)
        }
      case .userCancelled: notice = Notice(message: "Acquisto annullato.", product: id)
      @unknown default:
        notice = Notice(message: "Esito sconosciuto. Verifica gli acquisti.", product: id)
      }
    } catch { notice = Notice(message: "Acquisto non completato. Riprova più tardi.", product: id) }
  }

  func restore() async {
    guard Self.enabled, !busy else { return }
    busy = true
    defer { busy = false }
    do {
      try await AppStore.sync()
      await reconcile()
      notice = Notice(
        message: unlocked.isEmpty ? "Nessun acquisto trovato." : "Acquisti ripristinati.")
    } catch { notice = Notice(message: "Ripristino non riuscito. Riprova quando sei online.") }
  }
}
