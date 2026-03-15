import Foundation

/// Main SDK entry point. Call `configure` once after ATT and consent are ready;
/// then load ads (e.g. ``BannerAdView/load(placementId:)``).
public enum SDK {

    private static let lock = NSLock()
    private static var _current: SDKConfiguration?

    /// Current configuration, or nil if not configured.
    public static var current: SDKConfiguration? {
        lock.lock()
        defer { lock.unlock() }
        return _current
    }

    /// Configures the SDK. Call once after ATT and consent are collected.
    /// - Parameters:
    ///   - appId: Your application ID (required).
    ///   - placementIds: Ad placement/unit IDs (required, non-empty).
    ///   - attStatus: App Tracking Transparency authorization status.
    ///   - consentString: Optional GDPR/TCF or CCPA consent string.
    ///   - baseURL: Optional backend base URL; nil uses default placeholder.
    ///   - verbose: Enable verbose logging.
    ///   - completion: Called on the main queue with true if configuration was applied.
    public static func configure(
        appId: String,
        placementIds: [String],
        attStatus: ATTStatus,
        consentString: String? = nil,
        baseURL: String? = nil,
        verbose: Bool = false,
        completion: ((Bool) -> Void)? = nil
    ) {
        let config = SDKConfiguration(
            appId: appId,
            placementIds: placementIds,
            attStatus: attStatus,
            consentString: consentString,
            baseURL: baseURL,
            verbose: verbose
        )
        let valid = config.appId.count > 0 && !config.placementIds.isEmpty
        lock.lock()
        if valid { _current = config }
        lock.unlock()
        DispatchQueue.main.async {
            completion?(valid)
        }
    }

    /// Resets current configuration. For testing only; allows tests to simulate configMissing.
    internal static func resetForTesting() {
        lock.lock()
        _current = nil
        lock.unlock()
    }

    // MARK: - Factory (trả về protocol – app chỉ phụ thuộc InterstitialAdProtocol)

    /// Tạo interstitial ad. App nên khai báo biến kiểu ``InterstitialAdProtocol`` và gán delegate.
    public static func makeInterstitialAd() -> InterstitialAdProtocol {
        InterstitialAd()
    }
}
