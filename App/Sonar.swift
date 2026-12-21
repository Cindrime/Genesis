import SwiftUI

struct Sonar: View {
  let world: World
  var body: some View {
    Canvas { context, size in
      let radius = size.width / 2
      let origin = CGPoint(x: radius, y: radius)
      let reach = world.ocean.sight(for: world.player.dna)
      func mark(_ pos: V, _ color: Color, _ r: CGFloat) {
        let d = pos - world.player.pos
        guard d.length < reach else { return }
        let x = origin.x + CGFloat(d.x / reach) * radius
        let y = origin.y + CGFloat(d.y / reach) * radius
        context.fill(
          Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
          with: .color(color))
      }
      for scale in [CGFloat(0.5), 1] {
        let r = radius * scale
        context.stroke(
          Path(ellipseIn: CGRect(x: radius - r, y: radius - r, width: 2 * r, height: 2 * r)),
          with: .color(.mint.opacity(0.36)))
      }
      for p in world.food { mark(p, .green, 1.3) }
      for p in World.vents {
        mark(p, .red.opacity(0.46), radius * CGFloat(World.ventRadius) / CGFloat(reach))
      }
      for a in world.animals.dropFirst() where a.hp > 0 {
        mark(a.pos, a.rank >= 2 ? .orange : .cyan, 2.4)
      }
      if let titan = world.ocean.giant {
        mark(
          titan.pos, titan.kind.hostile ? .pink.opacity(0.55) : .mint.opacity(0.55),
          radius * CGFloat((titan.kind.hostile ? titan.strikeRadius : titan.radius) / reach))
        if titan.trailDuration > 0 {
          for i in 1...12 {
            mark(titan.forecast(titan.trailDuration * Float(i) / 12), .white, 0.85)
          }
        }
      }
      var heading = Path()
      heading.move(to: origin)
      let course = -world.player.yaw
      heading.addLine(
        to: CGPoint(x: radius + CGFloat(sin(course)) * 10, y: radius - CGFloat(cos(course)) * 10))
      context.stroke(heading, with: .color(.white), lineWidth: 1.5)
      mark(world.player.pos, .white, 2.2)
    }.frame(width: 84, height: 84).clipShape(Circle()).background(
      .black.opacity(0.34), in: Circle()
    ).allowsHitTesting(
      false)
  }
}
