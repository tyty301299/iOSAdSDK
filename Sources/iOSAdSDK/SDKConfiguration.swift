import Foundation

/// In-memory SDK configuration. Set via `SDK.configure(...)`.
public struct SDKConfiguration: Sendable {
    /// Your application ID.
    public let appId: String
    /// Ad placement/unit IDs allowed for this app.
    public let placementIds: [String]
    /// App Tracking Transparency authorization status.
    public let attStatus: ATTStatus
    /// Optional GDPR/TCF or CCPA consent string.
    public let consentString: String?
    /// Backend base URL for ad requests; uses default if nil at configure time.
    public let baseURL: String
    /// Whether verbose logging is enabled.
    public let verbose: Bool

    /// Creates a new configuration. Use ``SDK/configure(appId:placementIds:attStatus:consentString:baseURL:verbose:completion:)`` instead of calling this initializer directly.
    /// - Parameters:
    ///   - appId: Your application ID (required).
    ///   - placementIds: Ad placement IDs (required, non-empty).
    ///   - attStatus: ATT authorization status.
    ///   - consentString: Optional consent string.
    ///   - baseURL: Optional base URL; nil uses SDK default.
    ///   - verbose: Enable verbose logging.
    public init(
        appId: String,
        placementIds: [String],
        attStatus: ATTStatus,
        consentString: String?,
        baseURL: String?,
        verbose: Bool
    ) {
        self.appId = appId
        self.placementIds = placementIds
        self.attStatus = attStatus
        self.consentString = consentString
        self.baseURL = baseURL ?? SDKConstants.defaultBaseURL
        self.verbose = verbose
    }

    /// Returns true when the SDK may request personalized ads (ATT authorized and consent provided if required).
    /// Stub: in Phase 1 we only check ATT; full TCF/CCPA logic can be added later.
    public var canRequestPersonalizedAds: Bool {
        guard attStatus == .authorized else { return false }
        // In regulated regions consent string would be required; for Phase 1 we allow nil.
        return true
    }
}

/// SDK constants (base URL placeholder, default banner and MREC sizes).
public enum SDKConstants {
    /// Default backend base URL used when `baseURL` is nil at configure.
    public static let defaultBaseURL = "https://ads.example.com/v1"
    /// Standard banner width in points (320).
    public static let bannerWidth: CGFloat = 320
    /// Standard banner height in points (50).
    public static let bannerHeight: CGFloat = 50
    /// MREC (Medium Rectangle) width in points (300).
    public static let mrecWidth: CGFloat = 300
    /// MREC height in points (250).
    public static let mrecHeight: CGFloat = 250
}
