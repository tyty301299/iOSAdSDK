import Foundation

/// Delegate for rewarded (full-screen, not skippable) ad. User must complete to earn reward; then `didRewardUser` is called before dismiss.
public protocol RewardedAdDelegate: AnyObject {
    /// Rewarded ad finished loading and is ready to show.
    func rewardedAdDidLoad(_ ad: RewardedAd)
    /// Load or show failed.
    func rewardedAd(_ ad: RewardedAd, didFailWithError error: SDKAdError)
    /// Rewarded ad was presented.
    func rewardedAdDidShow(_ ad: RewardedAd)
    /// Rewarded ad was dismissed (after user completed and received reward).
    func rewardedAdDidDismiss(_ ad: RewardedAd)
    /// User earned the reward (called when user taps Complete; then the ad dismisses).
    func rewardedAd(_ ad: RewardedAd, didRewardUser reward: Reward)
}
