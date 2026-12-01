import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  var reminderLaunchPayload: String?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "kok_fit/reminders",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "takeLaunchPayload" {
        let payload = self?.reminderLaunchPayload
        self?.reminderLaunchPayload = nil
        result(payload)
        return
      }
      if call.method == "timeZone" {
        result(TimeZone.autoupdatingCurrent.identifier)
        return
      }
      guard call.method == "openSettings" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let settings: String
      if #available(iOS 15.4, *) {
        settings = UIApplication.openNotificationSettingsURLString
      } else {
        settings = UIApplication.openSettingsURLString
      }
      guard let url = URL(string: settings) else {
        result(false)
        return
      }
      UIApplication.shared.open(url, options: [:]) { opened in result(opened) }
    }
  }
}
