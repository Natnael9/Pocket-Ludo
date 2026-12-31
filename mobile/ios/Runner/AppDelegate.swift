import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "pocket_ludo/profile", binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      let prefs = UserDefaults.standard
      if call.method == "read", let key = call.arguments as? String {
        result(prefs.string(forKey: "pocket_ludo." + key))
      } else if call.method == "write", let args = call.arguments as? [String: String],
                let key = args["key"], let value = args["value"] {
        prefs.set(value, forKey: "pocket_ludo." + key)
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
