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
  var ranks = Array(repeating: 0, count: 8)
  subscript(_ g: Gene) -> Float { Float(ranks[g.rawValue]) }
  var total: Int { ranks.reduce(0, +) }
  var stage: Int { total >= 9 ? 3 : total >= 5 ? 2 : total >= 1 ? 1 : 0 }
  var title: String {
    ["I   Origine", "II   Adattamento", "III   Predominio", "IV   Apice"][stage]
  }
  var speed: Float { 3.65 + self[.fin] * 0.85 - self[.shell] * 0.48 - self[.tendril] * 0.21 }
  var agility: Float { 5 + self[.fin] * 2 - self[.thorn] * 0.65 }
  var sight: Float { 6.5 + self[.antenna] * 2 }
  var size: Float { 0.62 + Float(stage) * 0.19 }
  var power: Float { 13 + Float(stage) * 7 - self[.veil] * 2 }
  var armor: Float { 1 / (1 + 0.38 * self[.shell]) }
  var reach: Float { size + 0.45 + self[.tendril] * 0.68 }
  func price(_ g: Gene) -> Int { g.cost * (1 + ranks[g.rawValue]) + total * 3 }
  func anatomy() -> [Tissue] {
    var p = Morph.larva(fins: ranks[0])
    func add(
      _ a: V3, _ b: V3, _ w: Float, _ h: Float, _ color: Float, _ jaw: Bool = false,
      _ axial: Bool = false
    ) {
      p.append(
        Tissue(
          origin: a, extent: b, width: w, thickness: h, pigment: color,
          phase: a.x * 4 + a.z * 2 + color, axial: axial, jaw: jaw))
    }
    for i in 0..<stage {
      let f = Float(i)
      add(
        [0, 0, 0.28 + f * 0.32], [0, 0, 0.76], 0.35 - f * 0.063, 0.27 - f * 0.05, 3, false, true)
    }
    for x: Float in [-1, 1] {
      if stage > 0 { add([x * 0.21, 0, -0.46], [x * 0.145, 0, -0.62], 0.12, 0.11, 4, true) }
      if stage > 1 { add([x * 0.05, 0, 0.94], [x * 0.57, 0, 0.99], 0.18, 0.055, 2) }
      if stage > 2 {
        add([x * 0.24, 0.07, -0.51], [x * 1.25, 0, 0.5], 0.33, 0.09, 3)
        add([x * 0.23, 0.08, -0.51], [x * 1.16, 0, 0.41], 0.065, 0.062, 1)
      }
      for gene in Gene.allCases {
        for i in 0..<ranks[gene.rawValue] {
          let f = Float(i)
          switch gene {
          case .fin: break
          case .tendril:
            add(
              [x * 0.26, -0.08, -0.34], [x * (0.43 + 0.23 * f), 0, -1.06 - f * 0.52], 0.078, 0.068,
              2, true)
          case .thorn:
            for j in 0..<3 {
              add(
                [x * 0.33, 0, Float(j) * 0.27 - 0.31], [x * (0.45 + f * 0.21), 0.18 * f, 0.31],
                0.078, 0.078, 4)
            }
          case .shell:
            add(
              [x * 0.22, 0.21, -0.62 + 0.52 * f], [x * 0.04, 0, 0.85], 0.3, 0.17, 3, false, true)
          case .volt: add([x * 0.39, 0.16, -0.45 + f * 0.42], [x * 0.19, 0, 0.51], 0.12, 0.145, 5)
          case .veil:
            add([x * 0.19, -0.11, -0.31 + f * 0.39], [x * 0.48, 0, 1.53], 0.33, 0.033, 6)
          case .antenna:
            add([x * 0.16, 0.13, -0.44], [x * (0.53 + f * 0.34), 0.26, -0.63], 0.034, 0.04, 1)
          case .repair:
            add([x * 0.11, 0.19, 0.31 + f * 0.26], [x * 0.04, 0.15, 0.36], 0.093, 0.11, 7)
          }
        }
      }
    }
    return p
  }
}
