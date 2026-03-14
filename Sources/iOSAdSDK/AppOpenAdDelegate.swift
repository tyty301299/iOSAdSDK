import Foundation

/// Delegate for app open ad load, show, dismiss, and optional click.
public protocol AppOpenAdDelegate: AnyObject {
    /// App open ad finished loading and is ready to show.
    func appOpenAdDidLoad(_ ad: AppOpenAd)
    /// Load or show failed.
    func appOpenAd(_ ad: AppOpenAd, didFailWithError error: SDKAdError)
    /// App open ad was presented.
    func appOpenAdDidShow(_ ad: AppOpenAd)
    /// App open ad was dismissed by the user.
    func appOpenAdDidDismiss(_ ad: AppOpenAd)
    /// User tapped the ad (click-through). Optional.
    func appOpenAdDidReceiveClick(_ ad: AppOpenAd)
}
