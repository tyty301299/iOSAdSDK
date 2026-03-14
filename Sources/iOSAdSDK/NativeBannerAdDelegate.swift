import Foundation

/// Delegate for native banner ad load and failure. SDK provides **data only**; the app renders the ad in its own view (lighter/smaller layout).
public protocol NativeBannerAdDelegate: AnyObject {
    /// Native banner ad finished loading. Use `data` to render; app handles layout and tap to open clickURL.
    func nativeBannerAdDidLoad(_ ad: NativeBannerAd, data: NativeAdData)
    /// Load failed (e.g. config missing, invalid placement, consent required).
    func nativeBannerAd(_ ad: NativeBannerAd, didFailWithError error: SDKAdError)
}
