import UIKit
import iOSAdSDK
import GoogleMobileAds

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        configureSDK()
        return true
    }

    // Scene lifecycle: dùng SceneDelegate tạo window duy nhất (tránh hai window → quảng cáo present đúng key window).
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
        config.delegateClass = SceneDelegate.self
        return config
    }

    /// Cấu hình SDK. Nếu đã điền key thật trong Info.plist (GADApplicationIdentifier, AdMob*UnitId)
    /// thì dùng RealAdKeys; không thì dùng mock placement IDs.
    private func configureSDK() {
        RealAdKeys.logAllKeys()
        let placementIds = RealAdKeys.placementIdsForSDK()
        let appId = RealAdKeys.appIdForSDK()
        print("[SDK] configure appId: \(appId), placementIds: \(placementIds)")
        SDK.configure(
            appId: appId,
            placementIds: placementIds,
            attStatus: .authorized,
            consentString: nil,
            baseURL: nil,
            verbose: true
        ) { success in
            let mode = RealAdKeys.hasRealKeys ? "real keys" : "mock"
            print("SDK configure: \(success ? "success" : "failure") (\(mode))")
        }
        if RealAdKeys.hasRealKeys, let gadAppId = RealAdKeys.admobAppId {
            GADMobileAds.sharedInstance().start(completionHandler: nil)
            print("[GAD] started with App ID: \(gadAppId)")
        }
    }
}
