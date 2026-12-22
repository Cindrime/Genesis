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
  @Published var note = ""
  @Published var equipped = UserDefaults.standard.bool(forKey: "mantleAurora") {
    didSet { UserDefaults.standard.set(equipped, forKey: "mantleAurora") }
  }
  @Published var preview = false
  var glow: Bool { preview || (equipped && unlocked.contains(Self.aurora)) }
  var cultures: Set<Culture> { Set(Culture.allCases.filter { unlocked.contains($0.sku) }) }
  private var generation = 0

  private func recognized(_ t: Transaction) -> Bool {
    t.productType == .nonConsumable && Self.catalog.contains(t.productID)
  }

  func reconcile() async {
    guard Self.enabled else { return }
    generation += 1
    let ticket = generation
    var access = Set<String>()
    for await result in Transaction.currentEntitlements {
      guard case .verified(let t) = result, recognized(t), t.revocationDate == nil else { continue }
      access.insert(t.productID)
    }
    if ticket == generation { unlocked = access }
  }
  func listen() async {
    guard Self.enabled else { return }
    async let initial: Void = reconcile()
    let updates = Transaction.updates
    await initial
    for await update in updates {
      if Task.isCancelled { break }
      await accept(update)
    }
  }
  private func accept(_ result: VerificationResult<Transaction>) async {
    guard case .verified(let transaction) = result else {
      note = "Verifica Apple non riuscita. Riprova il ripristino."
      return
    }
    guard recognized(transaction) else { return }
    await reconcile()
    if transaction.revocationDate != nil {
      unlocked.remove(transaction.productID)
      note = "Acquisto revocato."
    } else {
      guard unlocked.contains(transaction.productID) else {
        note = "Conferma in corso. Controlla il ripristino."
        return
      }
      note = "Acquisto verificato."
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
      note = products.count == Self.catalog.count ? "" : "Alcuni articoli non sono disponibili."
    } catch { note = "Catalogo offline. Le prove gratuite restano disponibili." }
  }

  func buy(_ id: String) async {
    guard Self.enabled, !busy, !unlocked.contains(id), let product = products[id] else { return }
    busy = true
    defer { busy = false }
    do {
      switch try await product.purchase() {
      case .success(let result): await accept(result)
      case .pending: note = "In attesa di autorizzazione."
      case .userCancelled: note = "Acquisto annullato."
      @unknown default: note = "Esito sconosciuto. Verifica gli acquisti."
      }
    } catch { note = "Acquisto non completato. Riprova più tardi." }
  }

  func restore() async {
    guard Self.enabled, !busy else { return }
    busy = true
    defer { busy = false }
    do {
      try await AppStore.sync()
      await reconcile()
      note = unlocked.isEmpty ? "Nessun acquisto trovato." : "Acquisti ripristinati."
    } catch { note = "Ripristino non riuscito. Riprova quando sei online." }
  }
}
