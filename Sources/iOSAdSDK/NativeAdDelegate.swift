import Foundation

/// Delegate for native ad load and failure. SDK provides **data only**; the app renders the ad in its own view.
public protocol NativeAdDelegate: AnyObject {
    /// Native ad finished loading. Use `data` to render (headline, body, imageURL, ctaText, clickURL); app handles layout and tap to open clickURL.
    func nativeAdDidLoad(_ ad: NativeAd, data: NativeAdData)
    /// Load failed (e.g. config missing, invalid placement, consent required).
    func nativeAd(_ ad: NativeAd, didFailWithError error: SDKAdError)
}
