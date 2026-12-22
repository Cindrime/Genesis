import Foundation

struct GripLock: Codable {
  let index: Int
  let behind: Bool
}

/// A horizontal ellipse approximates the mantle at the level where the arms close.
/// Inputs and targets live in the hunter's local frame, before RealityKit's transform.
struct Grasp {
  let index: Int
  let center: V3
  let width: Float
  let length: Float
  let relativeYaw: Float
  let weight: Float
  private let angle: Float
  private let behind: Bool

  init(
    index: Int, hunter: Animal, prey: Animal, height: Float, remaining: Float, behind: Bool? = nil
  ) {
    self.index = index
    let d = (prey.pos - hunter.pos) / hunter.size
    let c = cos(hunter.yaw)
    let s = sin(hunter.yaw)
    center = [c * d.x - s * d.y, height / hunter.size, s * d.x + c * d.y]
    self.behind = behind ?? (center.z > 0)
    relativeYaw = prey.yaw - hunter.yaw
    width = 0.43 * prey.size / hunter.size
    length = 0.69 * prey.size / hunter.size
    let u = cos(relativeYaw)
    let v = sin(relativeYaw)
    angle = atan2(
      -(v * center.x + u * center.z) / length,
      -(u * center.x - v * center.z) / width)
    // 85 ms seek, variable hold, 75 ms release.
    let f = min(1, max(0, min((hunter.dna.phenotype.tether - remaining) / 0.085, remaining / 0.075)))
    let slack = min(1, max(0, (3.0 - d.length) * 2))
    weight = f * f * (3 - 2 * f) * slack * slack * (3 - 2 * slack)
  }

  func contact(side: Float, span: Float) -> V3 {
    let a = angle - side * (behind ? -1 : 1) * min(1.32, 0.42 + 0.34 * span)
    let x = width * cos(a)
    let z = length * sin(a)
    let c = cos(relativeYaw)
    let s = sin(relativeYaw)
    return center + V3(c * x + s * z, 0, -s * x + c * z)
  }
}

extension World {
  /// Only the first live victim is clasped. Secondary electrical targets keep their arcs.
  func grasp(at time: Float) -> Grasp? {
    guard !dead, let lock = heldPrey else { return nil }
    let i = lock.index
    guard i > 0, animals.indices.contains(i), animals[i].hp > 0,
      let remaining = animals[i].wounds?.tether, remaining > 0, player.dna[.tendril] > 0
    else { return nil }
    let h = 0.09 * (sin(2 * time + Float(i)) - sin(2 * time))
    let g = Grasp(
      index: i, hunter: player, prey: animals[i], height: h, remaining: remaining,
      behind: lock.behind)
    return g.weight > 0 ? g : nil
  }
}
