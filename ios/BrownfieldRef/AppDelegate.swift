import UIKit
import ReactBrownfield

@main
class AppDelegate: NSObject, UIApplicationDelegate {
  var window: UIWindow?
  func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    ReactNativeBrownfield.shared.startReactNative()
    window = UIWindow(frame: UIScreen.main.bounds)
    let reactNativeVC = ReactNativeViewController(moduleName: "main")
    window?.rootViewController = reactNativeVC
    window?.makeKeyAndVisible()
    
    return true
  }
}
