import Foundation

struct ShoreGuide {
  let message: String
  let direction: V?
  let danger: Bool

  init(_ message: String, _ direction: V? = nil, danger: Bool = false) {
    self.message = message
    self.direction = direction
    self.danger = danger
  }

  /// Guide around the leading edge of a corrosive vent, rather than into its centre.
  static func detour(from start: V, to target: V) -> V {
    let line = target - start
    let margin = Shore.hazardRadius + 0.30
    let walls = Shore.hazards.filter { Spine.gapSquared($0, start, target) < margin * margin }
    guard let vent = walls.min(by: { ($0 - start).length < ($1 - start).length }) else {
      return line
    }
    let normal = V(-line.y, line.x).unit
    let side: Float = ((start - vent) * normal).sum() < 0 ? -1 : 1
    let end = vent + normal * side * (margin + 0.7)
    return end - start
  }
}

extension World {
  var shoreObjective: String { shoreGuide?.message ?? "" }

  var shoreGuide: ShoreGuide? {
    guard let land = shore, !dead else { return nil }
    let pos = player.pos
    let pool = Shore.pool(at: pos)
    func direct(_ text: String, _ target: V, _ danger: Bool = false) -> ShoreGuide {
      ShoreGuide(text, ShoreGuide.detour(from: pos, to: target), danger: danger)
    }
    func nearest(_ points: [V]) -> V? {
      points.min { ($0 - pos).length < ($1 - pos).length }
    }
    if land.windup > 0 && (pos - Shore.nest).length < Shore.shockRadius + 0.25 {
      let d = pos - Shore.nest
      return ShoreGuide(
        "Onda dell’Alfa · Esci dall’anello", d.length > 0.01 ? d : V(0, 1), danger: true)
    }
    if let acid = nearest(Shore.hazards), Shore.acid(at: pos) {
      let d = pos - acid
      return ShoreGuide(
        "Corrosione · Esci dalla frattura", d.length > 0.01 ? d : V(1, 0), danger: true)
    }
    if incoming != nil || springing != nil { return ShoreGuide("Schiva di lato", danger: true) }
    if predatorGrip != nil { return ShoreGuide("Scatta per liberarti", danger: true) }
    if land.brood.guarding > 0, let pool {
      return direct("Difendi la schiusa · Resta nella pozza", Shore.pools[pool])
    }
    if land.oxygen < 32 || (pool != nil && land.oxygen < 74) {
      if pool != nil { return ShoreGuide("Respira nella pozza") }
      if let water = nearest(Shore.pools) {
        return direct("Ossigeno basso · Cerca acqua", water, true)
      }
    }
    if player.energy < 18 || player.needsSeed, let fruit = nearest(food) {
      return direct("Cerca un frutto ambrato", fruit, true)
    }
    if chargeLevel > 0 {
      if player.energy < attackCost(chargeLevel) {
        return ShoreGuide("Energia insufficiente", danger: true)
      }
      return ShoreGuide(
        chargeLevel >= 1 ? "Rilascia per colpire" : "Carica · \(Int(chargeLevel * 100))%")
    }
    if land.settled && land.brood.finish == nil {
      let n = land.brood.pools.count
      if !land.brood.carrying {
        return direct("Torna al nido · Prendi un uovo · \(n)/2", Shore.nest)
      }
      if let target = land.nextPool(from: pos) {
        let side = n == 0 ? "nord" : "sud"
        return direct("Dal nido a \(side) · \(n)/2 · \(Int(ceil(land.brood.moisture))) s",
          Shore.pools[target], land.brood.moisture < 6)
      }
    }
    if land.settled {
      if pool == 0 { return ShoreGuide("Il nido vive · Torna in mare o esplora") }
      return direct("Il nido vive · Passaggio per il mare", Shore.pools[0])
    }
    if canAdapt { return ShoreGuide("Adattamento pronto · " + land.nextOrgan) }
    if land.visited.count < land.needsPools,
      let next = nearest(
        Shore.pools.indices.filter { !land.visited.contains($0) }.map { Shore.pools[$0] })
    {
      return direct("Trova un’altra pozza · \(land.visited.count)/\(land.needsPools)", next)
    }
    if land.needsHunt {
      let prey = animals.dropFirst().filter { $0.hp > 0 && $0.rank < 2 }.map(\.pos)
      if let target = nearest(prey) { return direct("Caccia una preda terrestre", target) }
    }
    if land.fruits < land.needsFruit, let next = nearest(food) {
      return direct("Frutti ambrati · \(land.fruits)/\(land.needsFruit)", next)
    }
    if mass < land.cost, let next = nearest(food) {
      return direct("Biomassa · \(mass)/\(land.cost)", next)
    }
    if !land.alphaDefeated { return direct("Sconfiggi l’Alfa", Shore.nest) }
    if (pos - Shore.nest).length > Shore.rootRadius {
      return direct("Raggiungi il nido", Shore.nest)
    }
    return ShoreGuide("Radicamento · \(Int(100 * land.roots / Shore.rootTime))%")
  }
}
