import SwiftUI

struct FamilyGallery: View {
  @ObservedObject var game: Game
  @State private var gestureOrigin: Float?
  @State private var confirm = false
  private var world: World { game.world }
  private var count: Int { world.family?.past.count ?? 0 }
  private var number: Int { (world.family?.generation ?? 1) - game.familyDepth }
  private var current: Bool { game.familyDepth == 0 }

  var body: some View {
    GeometryReader { geo in
      HStack(spacing: 4) {
        viewport
        if let page = world.familyBranch(game.familyDepth) {
          VStack(alignment: .leading, spacing: 9) {
            HStack {
              Text(
                current
                  ? (world.dead ? (world.succession ? "SUCCESSIONE" : "ARCHIVIO") : "NIDO")
                  : "MEMORIA"
              ).tracking(2)
              Spacer(minLength: 3)
              Text(current && !world.dead ? "\(world.mass) biomassa" : "\(page.parent.total) gradi")
            }
            .font(.caption.bold().monospacedDigit()).foregroundStyle(Color.tissue)
            if !page.eggs.isEmpty { tabs(page) }
            ScrollView {
              notes(page)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 3)
            }
            .id(game.familyDepth * 10 + game.eggIndex)
            action(page)
          }
          .padding(15)
          .frame(width: geo.size.width * 0.46, height: geo.size.height)
          .lagoonPanel()
        }
      }
    }
    .padding(.vertical, 10)
    .accessibilityAction(.escape) { game.dismissFamily() }
    .confirmationDialog(
      "Schiudere l’uovo \(game.eggIndex + 1)?", isPresented: $confirm, titleVisibility: .visible
    ) {
      Button("Continua con questo erede") { game.hatchSelected() }
      Button("Annulla", role: .cancel) {}
    } message: {
      Text(
        "La scelta è definitiva. Gli altri embrioni resteranno visibili nell’albero della famiglia."
      )
    }
  }

  private var viewport: some View {
    VStack(spacing: 0) {
      HStack {
        Button(action: game.dismissFamily) {
          Label(world.dead ? "Menu" : "Diario", systemImage: "chevron.backward")
        }
        Spacer()
        Button {
          game.orbit = 0
        } label: {
          Image(systemName: "arrow.counterclockwise")
        }
        .accessibilityLabel("Ripristina l’inquadratura")
      }
      Color.clear.contentShape(Rectangle())
        .gesture(
          DragGesture(minimumDistance: 3).onChanged { drag in
            let start = gestureOrigin ?? game.orbit
            gestureOrigin = start
            game.orbit = start + Float(drag.translation.width) * 0.014
          }.onEnded { _ in gestureOrigin = nil }
        )
        .onTapGesture(count: 2) { game.orbit = 0 }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Albero della famiglia. Trascina per ruotarlo.")
        .accessibilityAdjustableAction { direction in
          switch direction {
          case .increment: game.orbit += .pi / 8
          case .decrement: game.orbit -= .pi / 8
          @unknown default: break
          }
        }
      HStack(spacing: 9) {
        if count > 0 {
          Button {
            game.selectFamily(game.familyDepth + 1)
          } label: {
            Image(systemName: "chevron.left")
          }
          .accessibilityLabel("Generazione precedente").disabled(game.familyDepth >= count)
        }
        VStack(spacing: 2) {
          Text("GENERAZIONE \(number)").tracking(1.7).font(.caption.bold()).foregroundStyle(
            Color.tissue)
          Text(current ? "Trascina per ruotare" : "Archivio · il ramo dorato è l’erede")
            .font(.caption2).multilineTextAlignment(.center)
        }.frame(maxWidth: .infinity)
        if count > 0 {
          Button {
            game.selectFamily(game.familyDepth - 1)
          } label: {
            Image(systemName: "chevron.right")
          }
          .accessibilityLabel("Generazione successiva").disabled(current)
        }
      }
    }
    .shadow(radius: 3)
    .padding(.horizontal, 8)
  }

  private func tabs(_ page: BroodBranch) -> some View {
    HStack(spacing: 7) {
      ForEach(page.eggs.indices, id: \.self) { i in
        let egg = page.eggs[i]
        let active = game.eggIndex == i
        let gold = page.chosen == i
        let ink = egg.pigment
        let tint =
          gold ? Color.orange : Color(red: Double(ink.x), green: Double(ink.y), blue: Double(ink.z))
        Button {
          game.eggIndex = i
        } label: {
          HStack(spacing: 6) {
            Image(
              systemName: gold
                ? "crown.fill" : (egg.ripe ? "checkmark.circle.fill" : "circle.dotted")
            )
            .foregroundStyle(tint)
            Text("\(i + 1)").font(.subheadline.bold())
          }
          .frame(maxWidth: .infinity, minHeight: 44)
          .background(tint.opacity(active ? 0.25 : 0.05), in: Capsule())
          .overlay(
            Capsule().stroke(active ? tint : Color.white.opacity(0.17), lineWidth: active ? 2 : 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Uovo \(i + 1), \(egg.ripe ? "maturo" : "in incubazione")")
        .accessibilityAddTraits(active ? .isSelected : [])
        .accessibilityIdentifier("brood-egg-\(i)")
      }
    }
  }

  @ViewBuilder private func notes(_ page: BroodBranch) -> some View {
    VStack(alignment: .leading, spacing: 9) {
      if current && world.dead && !world.succession {
        Text("La stirpe si è interrotta").font(.headline)
        Text(
          "Nessun uovo ha raggiunto la maturità. Puoi rivedere la tua famiglia fino all’inizio di una nuova vita."
        )
      }
      if page.eggs.indices.contains(game.eggIndex) {
        let egg = page.eggs[game.eggIndex]
        let status =
          page.chosen == game.eggIndex ? "Erede" : (egg.ripe ? "Maturo" : "In incubazione")
        Text("Uovo \(game.eggIndex + 1) · \(status)").font(.headline)
        if !egg.ripe {
          ProgressView(value: Double(egg.progress)).tint(Color.tissue)
          Text(
            current && world.dead
              ? "La crescita si è interrotta."
              : "\(Int(100 * egg.progress))% · \(current ? world.nestBearing : "Alla fine del ciclo")"
          )
        }
        Text("Eredità · " + egg.traits).bold()
        if let f = egg.dna.finPath { Text("Pinne · " + f.rawValue) }
        if let graft = egg.dna.specializations.first { Text("Innesto · " + graft.name) }
        if let gene = egg.novelty {
          Label("Mutazione inattesa · " + gene.name, systemImage: "sparkles")
            .font(.subheadline.bold()).foregroundStyle(.yellow)
          Text(gene.effect)
        }
        if !egg.dna.synergies.isEmpty {
          Text(egg.dna.synergies.joined(separator: " · ")).foregroundStyle(Color.tissue)
        }
        if current && world.succession {
          Text("L’erede nascerà qui, nello stesso oceano. Biomassa e catture ripartono da zero.")
        }
      } else if !world.dead || !current {
        Text(world.family == nil ? "Una casa nella Culla" : "Prepara la prossima vita").font(
          .headline)
        if world.family == nil {
          Text(
            "Con due gradi di base puoi fondare un nido permanente nella tua posizione, a meno di 10 m di profondità. Evita le sorgenti e i margini."
          )
        } else {
          Text(world.nestBearing).foregroundStyle(Color.tissue)
        }
        Text(
          "Deponi fino a tre uova per ciclo. Ogni embrione conserva parte del tuo corredo genetico. Il secondo svilupperà anche un organo inatteso."
        )
      }
      if current && !world.dead {
        Divider()
        Text(
          "Incubazione · 12 s vicino al nido, 36 s lontano. Nutrirti accelera la crescita. Alla morte puoi continuare con un solo uovo maturo."
        )
      } else if !current {
        Divider()
        Text("Genitore · " + page.parent.title).bold()
        Text(Gene.allCases.filter { page.parent[$0] > 0 }.map { $0.name }.joined(separator: " · "))
      }
    }
    .font(.footnote)
    .fixedSize(horizontal: false, vertical: true)
  }

  @ViewBuilder private func action(_ page: BroodBranch) -> some View {
    if !current {
      Button {
        game.selectFamily(0)
      } label: {
        Label("Al nido attuale", systemImage: "arrow.uturn.right").frame(maxWidth: .infinity)
      }
    } else if world.dead && !world.succession {
      Button(action: game.dismissFamily) {
        Label("Torna al menu", systemImage: "house").frame(maxWidth: .infinity)
      }
    } else if world.dead {
      let mature = page.eggs.indices.contains(game.eggIndex) && page.eggs[game.eggIndex].ripe
      Button {
        confirm = true
      } label: {
        Text(mature ? "Schiudi l’uovo \(game.eggIndex + 1)" : "Scegli un uovo maturo").frame(
          maxWidth: .infinity)
      }
      .buttonStyle(Glass(active: mature)).disabled(!mature).accessibilityIdentifier("brood-hatch")
    } else {
      let label = world.family == nil ? "Fonda il nido" : "Deponi un uovo"
      let blocked = world.broodBlock
      Button(action: game.payForBrood) {
        Text(blocked ?? "\(label) · \(world.broodCost) biomassa")
          .frame(maxWidth: .infinity).lineLimit(2).minimumScaleFactor(0.82)
      }
      .buttonStyle(Glass(active: blocked == nil)).disabled(blocked != nil)
      .accessibilityIdentifier("brood-deposit")
    }
  }
}
