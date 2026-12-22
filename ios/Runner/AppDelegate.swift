import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let analysisQueue = DispatchQueue(label: "szafa.pose", qos: .userInitiated)

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SzafaPoseAnalyzer") {
      registerPoseChannel(registrar.messenger())
    }
  }

  private func registerPoseChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "szafa/pose", binaryMessenger: messenger)
    channel.setMethodCallHandler { [analysisQueue] call, result in
      guard call.method == "analyze", let path = call.arguments as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      analysisQueue.async {
        let response: Any
        let start = Date()
        do {
          let analysis = try autoreleasepool {
            try PoseAnalyzer.analyze(url: URL(fileURLWithPath: path))
          }
          NSLog(
            "Analiza zdjęcia: punkty %d, maska %@, %.2f s", analysis.joints.count,
            analysis.mask == nil ? "nie" : "tak", Date().timeIntervalSince(start))
          response = [
            "width": PoseAnalyzer.maskWidth,
            "height": PoseAnalyzer.maskHeight,
            "mask": analysis.mask.map { FlutterStandardTypedData(bytes: $0) } ?? NSNull(),
            "joints": analysis.joints,
          ] as [String: Any]
        } catch {
          NSLog("Analiza zdjęcia nie powiodła się: %@", error.localizedDescription)
          response = FlutterError(
            code: "analysis_failed", message: error.localizedDescription, details: nil)
        }
        DispatchQueue.main.async { result(response) }
      }
    }
  }
}
