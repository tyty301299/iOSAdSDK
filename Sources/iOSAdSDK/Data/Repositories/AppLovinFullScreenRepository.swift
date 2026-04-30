import Foundation
#if canImport(AppLovinSDK)
import AppLovinSDK
#endif

/// Repository tích hợp mạng AppLovin MAX cho các định dạng FullScreen (Interstitial/AppOpen/Reward).
/// Code được bọc trong `#if canImport` để tương thích SPM.
final class AppLovinFullScreenRepository: LoadFullScreenAdUseCaseProtocol {
    
    init() {}
    
    func execute(placementId: String, completion: @escaping (Result<DisplayAdPayload, SDKAdError>) -> Void) {
        
        #if canImport(AppLovinSDK)
        guard ALSdk.shared().isInitialized else {
            completion(.failure(.configMissing))
            return
        }
        
        // Giả lập logic dùng AppLovin:
        // let interstitialAd = MAInterstitialAd(adUnitIdentifier: placementId)
        // interstitialAd.delegate = self
        // interstitialAd.load()
        
        // ... (Bắt các sự kiện didLoadAd, didFailToLoadAd để map về completion block)
        
        #else
        // Fallback khi AppLovin chưa được gắn vào project.
        print("⚠️ AppLovinSDK chưa được liên kết. Vui lòng thêm dependency vào Package.swift.")
        let mockPayload = DisplayAdPayload(imageURL: "https://picsum.photos/320/480", clickURL: "https://example.com", width: 320, height: 480)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            completion(.success(mockPayload))
        }
        #endif
    }
}
