import Foundation
#if canImport(UserMessagingPlatform)
import UserMessagingPlatform
#endif
import AppTrackingTransparency

/// Quản lý việc hiển thị Form đồng ý GDPR (UMP) và xin quyền ATT.
public final class PrivacyManager: CheckPrivacyUseCaseProtocol {
    
    public init() {}
    
    public func execute(from viewController: AnyObject?, completion: @escaping (Bool) -> Void) {
        // Tạm thời, do Package.swift chưa add UserMessagingPlatform, chúng ta giả lập luồng.
        // Khi add AppLovin/Google Mobile Ads, UMP sẽ được bật.
        
        // 1. Request ATT
        if #available(iOS 14, *) {
            if ATTrackingManager.trackingAuthorizationStatus == .notDetermined {
                ATTrackingManager.requestTrackingAuthorization { status in
                    DispatchQueue.main.async {
                        // Gọi tiếp UMP sau khi xin xong ATT
                        self.requestUMP(from: viewController, completion: completion)
                    }
                }
            } else {
                self.requestUMP(from: viewController, completion: completion)
            }
        } else {
            self.requestUMP(from: viewController, completion: completion)
        }
    }
    
    private func requestUMP(from viewController: AnyObject?, completion: @escaping (Bool) -> Void) {
        #if canImport(UserMessagingPlatform)
        // Nếu có thư viện UMP, sử dụng nó
        // let params = UMPRequestParameters()
        // UMPConsentInformation.sharedInstance.requestConsentInfoUpdate(with: params) { error in ... }
        #endif
        // Giả lập UMP hoàn thành thành công
        DispatchQueue.main.async {
            completion(true)
        }
    }
}
