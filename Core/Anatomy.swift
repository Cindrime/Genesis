import Foundation

typealias V3 = SIMD3<Float>
enum Motion: Int, Codable, CaseIterable {
    case idle, swim, dash, bite, escape, feed, hit, molt, death
}
struct Vertex {
    var p: V3
    var n: V3
    var uv: SIMD2<Float>
}
struct Tissue: Equatable {
    let origin: V3
    let extent: V3
    let width, thickness, pigment, phase: Float
    var axial = false
    var jaw = false
}
struct Anatomy {
    var parts: [Tissue] = []
    var budding = Set<Int>()
    var indices: [UInt32] = []
    var vertices: [Vertex] = []
    let rows, sides: Int

    init(parts: [Tissue], detailed: Bool) {
        self.parts = parts
        rows = detailed ? 20 : 10
        sides = detailed ? 14 : 7
        for k in parts.indices {
            let base = k*(rows+1)*sides
            for i in 0..<rows {
                for j in 0..<sides {
                    let a = base+i*sides+j, b = base+i*sides+(j+1)%sides
                    if i > 0 { indices += [a,b,a+sides].map(UInt32.init) }
                    if i < rows-1 { indices += [b,b+sides,a+sides].map(UInt32.init) }
                }
            }
        }
        vertices = Array(repeating: Vertex(p: .zero,n: .zero,uv: .zero),
                         count: parts.count*(rows+1)*sides)
        pose(0,.idle,0,0)
    }

    // Local forward is -Z. Every branch inherits the deformation at its root.
    mutating func pose(_ time: Float, _ action: Motion, _ progress: Float, _ bend: Float) {
        let beat = sin(Float.pi*progress)
        let pace: Float
        switch action {
        case .idle: pace = 0.18
        case .dash: pace = 1.65
        case .escape: pace = 1.35
        case .death: pace = 0
        default: pace = 0.78
        }
        let shock = action == .hit ? beat : 0
        let bloom = action == .molt ? beat : 0
        let snap = action == .bite ? beat : 0
        let gulp = action == .feed ? beat : 0
        let decay = action == .death ? progress : 0
        let stride = (rows+1)*sides
        for (k,o) in parts.enumerated() {
            let base = k*stride
            let angle = atan2(o.extent.x,o.extent.z)
            let pitch = atan2(o.extent.y,hypot(o.extent.x,o.extent.z))
            let lateral = V3(cos(angle),0,-sin(angle))
            let vertical = V3(-sin(angle)*sin(pitch),cos(pitch),-cos(angle)*sin(pitch))
            let u = min(1,progress*1.25)
            let growth: Float = action == .molt && budding.contains(k) ? max(0.012,u*u*(3-2*u)) : 1
            for r in 0...rows {
                let t = Float(r)/Float(rows)
                var c = o.origin + o.extent*(t*growth)
                let z = c.z
                let wave = sin(6*time-3*z)
                c.x += max(0,z+0.6)*(0.11*pace*wave + bend*0.23*z)
                c.y += 0.035*sin(3*time-z*4) - decay*t*t*0.5
                c.z *= 1-0.18*shock
                c.z -= max(0,-z)*snap*0.24
                if !o.axial {
                    let side: Float = o.extent.x < 0 ? -1 : 1
                    let ripple = sin(time*7+o.phase-t*5)
                    c.x += growth*t*t*side*(0.15*ripple*pace + bloom*0.32 - decay*0.4)
                    c.y += growth*t*(0.08+pace*0.18)*cos(time*5+o.phase-t*4)
                    if o.jaw {
                        c.x += side*t*(0.13*gulp-0.24*snap)
                        c.z -= t*snap*0.32
                    }
                }
                let s = max(0,sin(Float.pi*t))
                var radius = pow(s,o.axial ? 0.56 : 0.7)*(1.23-0.61*t)
                radius *= 1+0.054*sin(time*3-5*t)+0.26*bloom+0.2*shock-0.72*decay
                radius *= 1+gulp*0.32*(1-t)
                radius *= growth
                for j in 0..<sides {
                    let a = 2*Float.pi*Float(j)/Float(sides)
                    let x = cos(a)*radius*o.width*(1+0.055*cos(5*a+4*t))
                    let y = sin(a)*radius*o.thickness
                    let p = c + lateral*x + vertical*y
                    vertices[base+r*sides+j] = Vertex(p:p,n:.zero,uv:[o.pigment,t])
                }
            }
            for r in 0...rows {
                for j in 0..<sides {
                    let i = base+r*sides+j
                    let ring = base+min(rows-1,max(1,r))*sides
                    let a = vertices[ring+(j+1)%sides].p - vertices[ring+(j+sides-1)%sides].p
                    let b = vertices[min(i+sides,base+stride-sides+j)].p - vertices[max(base+j,i-sides)].p
                    let n = V3(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x)
                    vertices[i].n = n / max(0.000001,sqrt(n.x*n.x+n.y*n.y+n.z*n.z))
                }
            }
        }
    }
}
enum Morph {
    static func larva(fins: Int) -> [Tissue] {
        var p = [
            Tissue(origin:[0,0,-0.83],extent:[0,0,1.67],width:0.51,thickness:0.39,pigment:0,phase:0,axial:true),
            Tissue(origin:[0,0.27,-0.55],extent:[0,0,0.68],width:0.22,thickness:0.19,pigment:1,phase:0,axial:true),
            Tissue(origin:[0,0,0.44],extent:[0,0,1.18],width:0.135,thickness:0.09,pigment:2,phase:1)
        ]
        for i in 0..<fins {
            for x: Float in [-1,1] {
                p.append(Tissue(origin:[0.22*x,0,Float(i)*0.3-0.34],extent:[0.78*x,0,0.83],
                                width:0.25,thickness:0.052,pigment:2,phase:Float(i)+x))
            }
        }
        return p
    }
}
