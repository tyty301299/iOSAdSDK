import Foundation

/// Delegate for interstitial (full-screen) ad load, show, dismiss, and optional click.
/// Parameter `ad` là ``InterstitialAdProtocol`` để app chỉ phụ thuộc protocol.
public protocol InterstitialAdDelegate: AnyObject {
    /// Interstitial finished loading and is ready to show.
    func interstitialAdDidLoad(_ ad: InterstitialAdProtocol)
    /// Load or show failed.
    func interstitialAd(_ ad: InterstitialAdProtocol, didFailWithError error: SDKAdError)
    /// Interstitial was presented (onShown).
    func interstitialAdDidShow(_ ad: InterstitialAdProtocol)
    /// Interstitial was dismissed by the user.
    func interstitialAdDidDismiss(_ ad: InterstitialAdProtocol)
    /// User tapped the ad (click-through). Implement with an empty body if you do not need to handle clicks.
    func interstitialAdDidReceiveClick(_ ad: InterstitialAdProtocol)
}
