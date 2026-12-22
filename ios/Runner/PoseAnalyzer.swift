import CoreImage
import Foundation
import Vision

/// Maska postaci i punkty ciała ze zdjęcia. Wszystko liczy telefon.
struct PoseAnalysis {
  /// Krycie 0–255, wiersz po wierszu od góry; nil, gdy nie widać postaci.
  let mask: Data?

  /// Nazwa punktu -> x, y jako ułamki kadru, od lewego górnego rogu.
  let joints: [String: [Double]]
}

enum PoseAnalyzer {
  static let maskWidth = 432
  static let maskHeight = 768

  private static let names: [VNHumanBodyPoseObservation.JointName: String] = [
    .nose: "nose", .neck: "neck",
    .leftShoulder: "leftShoulder", .rightShoulder: "rightShoulder",
    .leftElbow: "leftElbow", .rightElbow: "rightElbow",
    .leftWrist: "leftWrist", .rightWrist: "rightWrist",
    .leftHip: "leftHip", .rightHip: "rightHip",
    .leftKnee: "leftKnee", .rightKnee: "rightKnee",
    .leftAnkle: "leftAnkle", .rightAnkle: "rightAnkle",
  ]

  static func analyze(url: URL) throws -> PoseAnalysis {
    guard let image = CIImage(contentsOf: url, options: [.applyOrientationProperty: true]) else {
      throw CocoaError(.fileReadCorruptFile)
    }
    let handler = VNImageRequestHandler(ciImage: image)
    let joints = try detectJoints(handler)
    let mask = try personMask(handler, joints: joints)
    return PoseAnalysis(mask: mask.flatMap { render($0) }, joints: joints)
  }

  private static func detectJoints(_ handler: VNImageRequestHandler) throws -> [String: [Double]] {
    let request = VNDetectHumanBodyPoseRequest()
    try handler.perform([request])
    // Przy kilku osobach wybieramy najlepiej widoczną.
    guard let body = request.results?.max(by: { $0.confidence < $1.confidence }) else { return [:] }
    var joints: [String: [Double]] = [:]
    for (name, point) in try body.recognizedPoints(.all) where point.confidence > 0.3 {
      if let key = names[name] { joints[key] = [Double(point.x), 1 - Double(point.y)] }
    }
    return joints
  }

  private static func personMask(
    _ handler: VNImageRequestHandler, joints: [String: [Double]]
  ) throws -> CVPixelBuffer? {
    if #available(iOS 17.0, macOS 14.0, *) {
      let request = VNGenerateForegroundInstanceMaskRequest()
      try handler.perform([request])
      guard let result = request.results?.first else { return nil }
      let instances = pickInstances(result, joints: joints)
      return try result.generateScaledMaskForImage(forInstances: instances, from: handler)
    }
    let request = VNGeneratePersonSegmentationRequest()
    request.qualityLevel = .accurate
    request.outputPixelFormat = kCVPixelFormatType_OneComponent8
    try handler.perform([request])
    return request.results?.first?.pixelBuffer
  }

  /// Obiekty, na których leżą punkty ciała, a bez pozy największy z nich.
  @available(iOS 17.0, macOS 14.0, *)
  private static func pickInstances(
    _ result: VNInstanceMaskObservation, joints: [String: [Double]]
  ) -> IndexSet {
    guard result.allInstances.count > 1 else { return result.allInstances }
    let labels = result.instanceMask
    CVPixelBufferLockBaseAddress(labels, .readOnly)
    defer { CVPixelBufferUnlockBaseAddress(labels, .readOnly) }
    guard let base = CVPixelBufferGetBaseAddress(labels) else { return result.allInstances }
    let width = CVPixelBufferGetWidth(labels)
    let height = CVPixelBufferGetHeight(labels)
    let stride = CVPixelBufferGetBytesPerRow(labels)
    let pixels = base.assumingMemoryBound(to: UInt8.self)

    var picked = IndexSet()
    for point in joints.values {
      let x = min(max(Int(point[0] * Double(width)), 0), width - 1)
      let y = min(max(Int(point[1] * Double(height)), 0), height - 1)
      let label = Int(pixels[y * stride + x])
      if label > 0 { picked.insert(label) }
    }
    if !picked.isEmpty { return picked }

    var areas: [Int: Int] = [:]
    for y in 0..<height {
      for x in 0..<width where pixels[y * stride + x] > 0 {
        areas[Int(pixels[y * stride + x]), default: 0] += 1
      }
    }
    return areas.max { $0.value < $1.value }.map { IndexSet(integer: $0.key) } ?? result.allInstances
  }

  private static func render(_ buffer: CVPixelBuffer) -> Data? {
    let source = CIImage(cvPixelBuffer: buffer)
    let scaled = source.transformed(
      by: CGAffineTransform(
        scaleX: CGFloat(maskWidth) / source.extent.width,
        y: CGFloat(maskHeight) / source.extent.height),
      highQualityDownsample: true)
    var bytes = Data(count: maskWidth * maskHeight)
    bytes.withUnsafeMutableBytes { pointer in
      CIContext(options: [.workingColorSpace: NSNull()]).render(
        scaled, toBitmap: pointer.baseAddress!, rowBytes: maskWidth,
        bounds: CGRect(x: 0, y: 0, width: maskWidth, height: maskHeight),
        format: .R8, colorSpace: nil)
    }
    return bytes.contains { $0 > 127 } ? bytes : nil
  }
}
