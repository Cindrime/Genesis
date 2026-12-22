import Combine
import CoreImage
import Foundation
import ImageIO
import UIKit

/// One serial Core Image context per review. A proof is downsampled only for display.
/// Printing always starts from the immutable, unannotated RealityKit exposure.
private actor FilmDeveloper {
  private let context = CIContext(options: [.cacheIntermediates: false])

  enum Fault: Error { case input, conversion }

  func render(_ source: URL, recipe: FilmRecipe, proof: Bool) throws -> Data {
    try Task.checkCancellation()
    if !proof && recipe.natural { return try Data(contentsOf: source) }
    guard var image = CIImage(contentsOf: source, options: [.applyOrientationProperty: true]),
      let space = CGColorSpace(name: CGColorSpace.sRGB), !image.extent.isEmpty
    else { throw Fault.input }

    let longest = max(image.extent.width, image.extent.height)
    if proof && longest > 1024 {
      let scale = 1024 / longest
      image = image.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
    }
    let frame = image.extent.integral
    if recipe.tone != .original {
      let rows = recipe.tone.rows
      func vector(_ row: V3) -> CIVector {
        CIVector(x: CGFloat(row.x), y: CGFloat(row.y), z: CGFloat(row.z), w: 0)
      }
      image = image.applyingFilter("CIColorMatrix", parameters: [
        "inputRVector": vector(rows.0), "inputGVector": vector(rows.1), "inputBVector": vector(rows.2)
      ])
      image = image.applyingFilter("CIVignette", parameters: [
        kCIInputIntensityKey: recipe.tone.vignette, kCIInputRadiusKey: 1.35
      ])
    }
    if recipe.stops != 0 {
      image = image.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: recipe.stops])
    }
    let size = V(Float(frame.width), Float(frame.height))
    let short = min(size.x, size.y)
    let spread = recipe.radius(short)
    if spread > 0 {
      let point = recipe.focusPixel(size)
      let center = CIVector(x: frame.minX + CGFloat(point.x), y: frame.minY + CGFloat(point.y))
      let gradient = CIFilter(name: "CIRadialGradient", parameters: [
        "inputCenter": center, "inputRadius0": 0.13 * short, "inputRadius1": 0.67 * short,
        "inputColor0": CIColor(red: 1, green: 1, blue: 1),
        "inputColor1": CIColor(red: 0, green: 0, blue: 0)
      ])
      guard let mask = gradient?.outputImage else { throw Fault.conversion }
      let soft = image.clampedToExtent().applyingFilter("CIGaussianBlur", parameters: [
        kCIInputRadiusKey: spread
      ]).cropped(to: frame)
      image = image.applyingFilter("CIBlendWithMask", parameters: [
        kCIInputBackgroundImageKey: soft, kCIInputMaskImageKey: mask.cropped(to: frame)
      ])
    }
    try Task.checkCancellation()
    let quality = CIImageRepresentationOption(rawValue: kCGImageDestinationLossyCompressionQuality as String)
    guard let data = context.jpegRepresentation(
      of: image.cropped(to: frame), colorSpace: space, options: [quality: proof ? 0.91 : 0.97]
    ) else { throw Fault.conversion }
    return data
  }
}

@MainActor final class FilmSession: ObservableObject {
  let source: URL
  private let developer = FilmDeveloper()
  private var job: Task<Void, Never>?
  @Published private(set) var image: UIImage?
  @Published private(set) var output: URL?
  @Published private(set) var busy = true
  @Published private(set) var issue: String?
  @Published var recipe = FilmRecipe() {
    didSet {
      guard recipe != oldValue else { return }
      output = nil
      render(proof: true)
    }
  }

  init(source: URL) {
    self.source = source
    render(proof: true)
  }

  func discard() {
    job?.cancel()
    job = nil
  }

  func printImage() {
    guard !busy, image != nil, issue == nil else { return }
    render(proof: false)
  }

  func retry() { render(proof: true) }

  private func render(proof: Bool) {
    job?.cancel()
    busy = true
    issue = nil
    let choice = recipe
    job = Task { [weak self, source, developer] in
      do {
        if proof { try await Task.sleep(for: .milliseconds(64)) }
        let bytes = try await developer.render(source, recipe: choice, proof: proof)
        try Task.checkCancellation()
        guard let self, self.recipe == choice else { return }
        if proof {
          guard let preview = UIImage(data: bytes) else { throw FilmDeveloper.Fault.conversion }
          self.image = preview
        } else {
          self.output = try PhotoVault().store(bytes, token: UUID())
        }
        self.busy = false
      } catch {
        guard !Task.isCancelled, let self else { return }
        self.busy = false
        self.issue = "Impossibile elaborare la foto. Lo scatto originale è al sicuro."
      }
    }
  }
}
