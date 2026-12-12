import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    excludePracticeDataFromBackup()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }

  private func excludePracticeDataFromBackup() {
    let manager = FileManager.default
    guard let support = try? manager.url(
      for: .applicationSupportDirectory,
      in: .userDomainMask,
      appropriateFor: nil,
      create: true
    ) else { return }

    for folder in ["soz", "soz-recordings"] {
      var directory = support.appendingPathComponent(folder, isDirectory: true)
      guard (try? manager.createDirectory(at: directory, withIntermediateDirectories: true)) != nil
      else { continue }
      var attributes = URLResourceValues()
      attributes.isExcludedFromBackup = true
      try? directory.setResourceValues(attributes)
    }
  }
}
