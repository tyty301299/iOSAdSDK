import Foundation

/// Shared validation for config, placement, and consent. Used by repositories before calling loaders.
enum ConfigValidator {

    /// Returns nil if valid; otherwise returns the appropriate SDKAdError. Does not perform async work.
    static func validate(placementId: String) -> SDKAdError? {
        guard let config = SDK.current else { return .configMissing }
        guard config.placementIds.contains(placementId) else { return .invalidPlacement }
        guard config.canRequestPersonalizedAds else { return .consentRequired }
        return nil
    }
}
