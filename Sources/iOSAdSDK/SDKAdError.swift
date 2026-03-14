import Foundation

/// Errors returned by the SDK for load/show failures. All failure callbacks use this type.
/// Use the associated value of ``networkError(underlying:)`` for debugging when present.
public enum SDKAdError: Error, Sendable {
    /// No ad fill for the placement.
    case noFill
    /// Network request failed.
    case networkError(underlying: Error?)
    /// SDK not configured or required config missing.
    case configMissing
    /// Request timed out.
    case timeout
    /// Placement ID not valid or not in configured list.
    case invalidPlacement
    /// Server response was invalid or unparseable.
    case invalidResponse
    /// Consent or ATT required before personalized ad request.
    case consentRequired
    /// Show was called before the ad finished loading (e.g. Interstitial/App Open not ready).
    case adNotReady
    /// App Open was not shown because the frequency cap (e.g. once per 4 hours) was not yet elapsed.
    case frequencyCapped
}
