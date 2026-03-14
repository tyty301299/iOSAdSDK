import Foundation

/// Delegate for banner load and click events.
public protocol BannerAdDelegate: AnyObject {
    /// Banner finished loading and is ready to display.
    /// - Parameter banner: The banner view that loaded.
    func bannerAdDidLoad(_ banner: BannerAdView)
    /// Banner load failed.
    /// - Parameters:
    ///   - banner: The banner view that failed.
    ///   - error: The error (e.g. noFill, networkError, configMissing).
    func bannerAd(_ banner: BannerAdView, didFailWithError error: SDKAdError)
    /// User tapped the banner (click-through).
    /// - Parameter banner: The banner view that was clicked.
    func bannerAdDidReceiveClick(_ banner: BannerAdView)
}
