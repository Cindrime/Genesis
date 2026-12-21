import Foundation

/// Convex support of the mantle along a horizontal axis. Fins, tendrils and
/// flexible tails can overlap without pushing other swimmers out of the way.
extension Animal {
  func mantleSupport(_ axis: V) -> Float {
    let along = (axis * V(sin(yaw), cos(yaw))).sum()
    let width: Float = 0.51
    let length: Float = 0.835
    return size * sqrt(width * width + (length * length - width * width) * along * along)
  }
}

extension World {
  /// One sweep through the school followed by a second, cheaper pass around the player.
  /// Visit pairs in a defined order so archived games resume identically.
  mutating func separateMantles(protectingLarva: Bool = false) {
    for i in animals.indices.dropFirst() where animals[i].hp > 0 {
      for j in 0..<i where animals[j].hp > 0 {
        separate(i, j, yielding: protectingLarva && j == 0)
      }
    }
    for i in animals.indices.dropFirst().reversed() where animals[i].hp > 0 {
      separate(i, 0, yielding: protectingLarva)
    }
  }

  private mutating func separate(_ i: Int, _ j: Int, yielding: Bool) {
    let offset = animals[i].pos - animals[j].pos
    let square = (offset * offset).sum()
    // No two bodies can touch outside this radius, even at Apice.
    guard square <= 4.3 else { return }
    let a = animals[i]
    let b = animals[j]
    let span = a.size + b.size
    guard square < span * span * 0.71 else { return }
    let distance = sqrt(square)
    let axis: V
    if distance > 0.00001 {
      axis = offset / distance
    } else {
      let angle = Float(11 * i + 7 * j) * 2.399963
      axis = V(cos(angle), sin(angle))
    }
    let overlap = a.mantleSupport(axis) + b.mantleSupport(axis) - distance
    guard overlap > 0 else { return }
    // Smaller swimmers yield further. A pinned body transfers the remainder to its partner.
    // In the protected nursery even grazers yield to the chemical trail.
    let share: Float = yielding ? 1 : b.size * b.size / (a.size * a.size + b.size * b.size)
    var pa = (a.pos + axis * overlap * share).limited(22)
    let taken = ((pa - a.pos) * axis).sum()
    let pb = (b.pos - axis * (overlap - taken)).limited(22)
    let residue = overlap - taken - ((b.pos - pb) * axis).sum()
    if residue > 0.00001 { pa = (pa + axis * residue).limited(22) }
    animals[i].pos = pa
    animals[j].pos = pb
    let closing = ((b.vel - a.vel) * axis).sum()
    if closing > 0 {
      let impulse = axis * (closing * 1.06)
      animals[i].vel += impulse * share
      animals[j].vel -= impulse * (1 - share)
      if closing > 1 {
        let flex = min(0.35, closing * 0.08)
        let sideA = (V(cos(a.yaw), -sin(a.yaw)) * axis).sum()
        let sideB = (V(cos(b.yaw), -sin(b.yaw)) * axis).sum()
        animals[i].bend = min(1, max(-1, a.bend + sideA * flex))
        if !yielding { animals[j].bend = min(1, max(-1, b.bend - sideB * flex)) }
      }
    }
  }
}
