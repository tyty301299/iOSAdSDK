import Foundation

/// Delegate for interstitial (full-screen) ad load, show, dismiss, and optional click.
public protocol InterstitialAdDelegate: AnyObject {
    /// Interstitial finished loading and is ready to show.
    func interstitialAdDidLoad(_ ad: InterstitialAd)
    /// Load or show failed.
    /// - Parameters:
    ///   - ad: The interstitial ad.
    ///   - error: The error (e.g. noFill, adNotReady, configMissing).
    func interstitialAd(_ ad: InterstitialAd, didFailWithError error: SDKAdError)
    /// Interstitial was presented (onShown).
    func interstitialAdDidShow(_ ad: InterstitialAd)
    /// Interstitial was dismissed by the user.
    func interstitialAdDidDismiss(_ ad: InterstitialAd)
    /// User tapped the ad (click-through). Implement with an empty body if you do not need to handle clicks.
    func interstitialAdDidReceiveClick(_ ad: InterstitialAd)
}
