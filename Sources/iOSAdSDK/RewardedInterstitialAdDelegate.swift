import Foundation

/// Delegate for rewarded interstitial (full-screen, skippable). If user taps Skip → didDismiss only.
/// If user taps Complete → didRewardUser(reward:) then didDismiss.
public protocol RewardedInterstitialAdDelegate: AnyObject {
    /// Rewarded interstitial finished loading and is ready to show.
    func rewardedInterstitialAdDidLoad(_ ad: RewardedInterstitialAd)
    /// Load or show failed.
    func rewardedInterstitialAd(_ ad: RewardedInterstitialAd, didFailWithError error: SDKAdError)
    /// Rewarded interstitial was presented.
    func rewardedInterstitialAdDidShow(_ ad: RewardedInterstitialAd)
    /// Rewarded interstitial was dismissed (after Skip or after Complete + reward).
    func rewardedInterstitialAdDidDismiss(_ ad: RewardedInterstitialAd)
    /// User earned the reward (only when user taps Complete; not called when user taps Skip).
    func rewardedInterstitialAd(_ ad: RewardedInterstitialAd, didRewardUser reward: Reward)
}
