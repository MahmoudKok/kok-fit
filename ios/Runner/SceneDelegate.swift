import Flutter
import UIKit
import UserNotifications

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    // With the scene lifecycle, iOS can supply a cold-start tap here.
    if let response = connectionOptions.notificationResponse,
       response.actionIdentifier == UNNotificationDefaultActionIdentifier,
       let payload = response.notification.request.content.userInfo["payload"] as? String,
       payload.hasPrefix("kok-fit-reminder|") {
      (UIApplication.shared.delegate as? AppDelegate)?.reminderLaunchPayload = payload
    }
    super.scene(scene, willConnectTo: session, options: connectionOptions)
  }
}
