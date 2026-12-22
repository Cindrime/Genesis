import Foundation

enum Gene: Int, CaseIterable, Codable {
  case fin, tendril, thorn, shell, volt, veil, antenna, repair
  var name: String {
    [
      "Pinne", "Tentacoli", "Spine", "Carapace", "Elettrociti", "Mimetismo", "Sensori",
      "Rigenerazione",
    ][rawValue]
  }
  var effect: String {
    [
      "Più agile e veloce · scatto costoso", "Presa a distanza · più attrito",
      "Contrattacco · meno agile", "Assorbe danni · più lenta", "Scarica ad area · consuma energia",
      "Meno rilevabile · morso debole", "Percezione estesa · metabolismo alto",
      "Cura rapida · consuma energia",
    ][rawValue]
  }
  var cost: Int { [4, 5, 5, 6, 8, 5, 4, 6][rawValue] }
}
struct DNA: Codable, Equatable, Hashable {
  var finPath: FinPath?
  var genome: Genome?
  var ranks = Array(repeating: 0, count: 8)
  subscript(_ g: Gene) -> Float { Float(ranks[g.rawValue]) }
  var total: Int { ranks.reduce(0, +) }
  static func stage(at rank: Int) -> Int { rank >= 9 ? 3 : rank >= 5 ? 2 : rank >= 1 ? 1 : 0 }
  static func size(at rank: Int) -> Float { 0.62 + Float(stage(at: rank)) * 0.19 }
  var stage: Int { Self.stage(at: total) }
  var title: String {
    ["I   Origine", "II   Adattamento", "III   Predominio", "IV   Apice"][stage]
  }
  var speed: Float { 3.65 + self[.fin] * 0.85 - self[.shell] * 0.48 - self[.tendril] * 0.21 + phenotype.speed }
  var agility: Float { 5 + self[.fin] * 2 - self[.thorn] * 0.65 + phenotype.agility }
  var sight: Float { 6.5 + self[.antenna] * 2 + phenotype.sight }
  var size: Float { Self.size(at: total) }
  var power: Float { 13 + Float(stage) * 7 - self[.veil] * 2 + phenotype.power }
  var armor: Float { phenotype.armor / (1 + 0.38 * self[.shell]) }
  var reach: Float { size + 0.45 + self[.tendril] * phenotype.armSpan }
  func price(_ g: Gene) -> Int { g.cost * (1 + ranks[g.rawValue]) + total * 3 }
  func anatomy() -> [Tissue] {
    var p = Morph.larva(fins: ranks[0], path: finPath)
    func add(
      _ a: V3, _ b: V3, _ w: Float, _ h: Float, _ color: Float, _ role: Organ
    ) {
      p.append(
        Tissue(
          origin: a, extent: b, width: w, thickness: h, pigment: color,
          phase: a.x * 4 + a.z * 2 + color, axial: role == .keel || role == .shell,
          jaw: role == .mandible || role == .tendril, organ: role))
    }
    add([0, 0.04, -0.72], [0, 0.02, 1.46], 0.082, 0.094, 7, .gut)
    for i in 0..<stage {
      let f = Float(i)
      add([0, 0, 0.28 + f * 0.32], [0, 0, 0.76], 0.35 - f * 0.063, 0.27 - f * 0.05, 3, .keel)
    }
    for x: Float in [-1, 1] {
      add([x * 0.19, 0.205, -0.65], [x * 0.097, 0.03, 0.32], 0.115, 0.111, 3, .iris)
      add([x * 0.23, 0.292, -0.58], [x * 0.026, 0.03, 0.15], 0.047, 0.055, 1, .pupil)
      if stage > 0 {
        add([x * 0.21, 0, -0.46], [x * 0.145, 0, -0.62], 0.12, 0.11, 4, .mandible)
        for k in 0..<3 {
          let offset = Float(k) * 0.108
          add([x * 0.31, 0.155, -0.28 + offset], [x * 0.22, 0.02, 0.19], 0.052, 0.045, 1, .gill)
        }
      }
      if stage > 1 {
        add([x * 0.05, 0, 0.94], [x * 0.57, 0, 0.99], 0.18, 0.055, 2, .fin)
        add([x * 0.17, 0.08, 0.48], [x * 0.67, 0.04, 1.63], 0.033, 0.026, 1, .streamer)
      }
      if stage > 2 {
        add([x * 0.24, 0.07, -0.51], [x * 1.25, 0, 0.5], 0.33, 0.09, 3, .shell)
        add([x * 0.23, 0.125, -0.51], [x * 1.16, 0, 0.41], 0.065, 0.062, 1, .gill)
        add([x * 0.29, 0.03, -0.38], [x * 1.03, 0.025, 1.91], 0.037, 0.028, 2, .streamer)
      }
      for gene in Gene.allCases {
        for i in 0..<ranks[gene.rawValue] {
          let f = Float(i)
          switch gene {
          case .fin: break
          case .tendril:
            add(
              [x * 0.26, -0.08, -0.34], [x * (0.59 + 0.24 * f), 0, -1.06 - f * 0.52], 0.078, 0.068,
              2, .tendril)
          case .thorn:
            for j in 0..<3 {
              let spine = Spine(side: x, row: j, grade: i + 1)
              add(spine.origin, spine.extent, Spine.width, 0.081, 4, .spine)
            }
          case .shell:
            add([x * 0.22, 0.21, -0.51 + 0.43 * f], [x * 0.04, 0, 0.85], 0.26, 0.17, 3, .shell)
          case .volt:
            add(
              [x * 0.32, 0.16, -0.39 + f * 0.42], [x * 0.19, 0, 0.51], 0.12, 0.145, 5, .electrocyte)
          case .veil:
            add([x * 0.19, -0.11, -0.31 + f * 0.39], [x * 0.48, 0, 1.53], 0.33, 0.033, 6, .veil)
          case .antenna:
            add(
              [x * 0.16, 0.13, -0.44], [x * (0.41 + f * 0.26), 0.26, -0.83], 0.039, 0.047, 1,
              .sensory)
          case .repair:
            add(
              [x * 0.11, 0.19, 0.31 + f * 0.26], [x * 0.04, 0.15, 0.36], 0.093, 0.11, 7,
              .electrocyte)
          }
        }
      }
    }
    sproutTraits(into: &p)
    return p
  }
}
