import Flutter
import UIKit
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Route notification taps (daily reminder) to flutter_local_notifications
    // while the app is in the foreground.
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // UIScene lifecycle (required on iOS 27): the engine is created with the
  // scene, so plugins and channels are registered here instead of in
  // didFinishLaunching.
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    TextRecognitionChannel.register(with: engineBridge.applicationRegistrar.messenger())
  }
}

/// Scan Text on iOS: recognizes text in an image file with Apple's Vision
/// framework. Dart side: `NativeTextRecognitionService`.
///
/// Vision is used instead of Google ML Kit because ML Kit's iOS binaries have
/// no arm64 simulator slice, which stops the whole app building for Apple
/// silicon simulators.
enum TextRecognitionChannel {
  static let name = "com.tallbutaverage.commonplacebook/text_recognition"

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: name, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "recognizeText" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let args = call.arguments as? [String: Any],
        let path = args["path"] as? String
      else {
        result(FlutterError(code: "bad_args", message: "Missing image path", details: nil))
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        let outcome = recognizeText(atPath: path)
        DispatchQueue.main.async {
          switch outcome {
          case .success(let text):
            result(text)
          case .failure(let error):
            result(
              FlutterError(
                code: "recognition_failed",
                message: error.localizedDescription,
                details: nil
              )
            )
          }
        }
      }
    }
  }

  /// Returns the recognized lines joined by newlines; empty when the image
  /// has no readable text.
  private static func recognizeText(atPath path: String) -> Result<String, Error> {
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = true
    if #available(iOS 16.0, *) {
      request.automaticallyDetectsLanguage = true
    }
    // The URL initializer applies the file's EXIF orientation.
    let handler = VNImageRequestHandler(url: URL(fileURLWithPath: path), options: [:])
    do {
      try handler.perform([request])
    } catch {
      return .failure(error)
    }
    let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
    return .success(lines.joined(separator: "\n"))
  }
}
