import Foundation

/// Đọc key quảng cáo thật (AdMob) từ Info.plist.
/// Điền GADApplicationIdentifier và các Ad Unit ID trong Info.plist để dùng quảng cáo thật.
enum RealAdKeys {

    private static let bundle = Bundle.main
    private static func string(for key: String) -> String? {
        (bundle.infoDictionary?[key] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// AdMob App ID (bắt đầu bằng ca-app-pub-...). Bắt buộc để khởi tạo Google Mobile Ads.
    static var admobAppId: String? {
        string(for: "GADApplicationIdentifier").flatMap { $0.isEmpty ? nil : $0 }
    }

    /// Ad Unit ID cho Banner.
    static var bannerUnitId: String? { string(for: "AdMobBannerUnitId").flatMap { $0.isEmpty ? nil : $0 } }
    /// Ad Unit ID cho Interstitial.
    static var interstitialUnitId: String? { string(for: "AdMobInterstitialUnitId").flatMap { $0.isEmpty ? nil : $0 } }
    /// Ad Unit ID cho Rewarded.
    static var rewardedUnitId: String? { string(for: "AdMobRewardedUnitId").flatMap { $0.isEmpty ? nil : $0 } }
    /// Ad Unit ID cho Rewarded Interstitial.
    static var rewardedInterstitialUnitId: String? { string(for: "AdMobRewardedInterstitialUnitId").flatMap { $0.isEmpty ? nil : $0 } }
    /// Ad Unit ID cho App Open.
    static var appOpenUnitId: String? { string(for: "AdMobAppOpenUnitId").flatMap { $0.isEmpty ? nil : $0 } }
    /// Ad Unit ID cho Native.
    static var nativeUnitId: String? { string(for: "AdMobNativeUnitId").flatMap { $0.isEmpty ? nil : $0 } }
    /// Ad Unit ID cho MREC.
    static var mrecUnitId: String? { string(for: "AdMobMrecUnitId").flatMap { $0.isEmpty ? nil : $0 } }
    /// Ad Unit ID cho Native Banner.
    static var nativeBannerUnitId: String? { string(for: "AdMobNativeBannerUnitId").flatMap { $0.isEmpty ? nil : $0 } }
    /// Ad Unit ID cho In-stream Video.
    static var inStreamVideoUnitId: String? { string(for: "AdMobInStreamVideoUnitId").flatMap { $0.isEmpty ? nil : $0 } }
    /// Ad Unit ID cho Playable.
    static var playableUnitId: String? { string(for: "AdMobPlayableUnitId").flatMap { $0.isEmpty ? nil : $0 } }

    /// Trả về true nếu đã điền ít nhất App ID (có thể dùng real ads khi đã thêm Google Mobile Ads SDK).
    static var hasRealKeys: Bool { admobAppId != nil }

    /// Danh sách placement IDs dùng cho SDK.configure: nếu có key thật thì dùng Ad Unit ID từ Info.plist, không thì dùng mock IDs.
    static func placementIdsForSDK() -> [String] {
        if hasRealKeys {
            return [
                bannerUnitId ?? "banner-1",
                mrecUnitId ?? "mrec-1",
                interstitialUnitId ?? "interstitial-1",
                appOpenUnitId ?? "appopen-1",
                rewardedUnitId ?? "rewarded-1",
                rewardedInterstitialUnitId ?? "rewarded-interstitial-1",
                nativeUnitId ?? "native-1",
                nativeBannerUnitId ?? "native-banner-1",
                inStreamVideoUnitId ?? "instream-video-1",
                playableUnitId ?? "playable-1"
            ]
        }
        return [
            "banner-1", "mrec-1", "interstitial-1", "appopen-1",
            "rewarded-1", "rewarded-interstitial-1", "native-1", "native-banner-1",
            "instream-video-1", "playable-1"
        ]
    }

    static func appIdForSDK() -> String {
        admobAppId ?? "sample-app-id"
    }

    /// Log toàn bộ data key ra console (App ID + từng Ad Unit ID).
    static func logAllKeys() {
        let keys: [(String, String?)] = [
            ("GADApplicationIdentifier", admobAppId),
            ("AdMobBannerUnitId", bannerUnitId),
            ("AdMobMrecUnitId", mrecUnitId),
            ("AdMobInterstitialUnitId", interstitialUnitId),
            ("AdMobAppOpenUnitId", appOpenUnitId),
            ("AdMobRewardedUnitId", rewardedUnitId),
            ("AdMobRewardedInterstitialUnitId", rewardedInterstitialUnitId),
            ("AdMobNativeUnitId", nativeUnitId),
            ("AdMobNativeBannerUnitId", nativeBannerUnitId),
            ("AdMobInStreamVideoUnitId", inStreamVideoUnitId),
            ("AdMobPlayableUnitId", playableUnitId),
        ]
        print("[RealAdKeys] hasRealKeys: \(hasRealKeys)")
        for (name, value) in keys {
            print("[RealAdKeys] \(name): \(value ?? "<empty>")")
        }
        print("[RealAdKeys] appIdForSDK(): \(appIdForSDK())")
        print("[RealAdKeys] placementIdsForSDK(): \(placementIdsForSDK())")
    }
}
