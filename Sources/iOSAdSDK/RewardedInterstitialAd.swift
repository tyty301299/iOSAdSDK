import UIKit

/// Default mock reward for rewarded interstitial (amount: 10, type: "coin").
private let defaultMockReward = Reward(amount: 10, type: "coin")

/// Skip delay before Skip button is enabled (seconds).
private let skipDelaySeconds: TimeInterval = 5

/// Full-screen rewarded interstitial ad: skippable (Skip after 5s) and has Complete for reward.
/// If user taps Skip → dismiss without reward (didDismiss only). If user taps Complete → didRewardUser(reward:) then didDismiss.
public final class RewardedInterstitialAd {

    /// Delegate for load, show, reward (on Complete), and dismiss. Weak reference.
    public weak var delegate: RewardedInterstitialAdDelegate?

    private lazy var viewModel: FullScreenAdViewModel = {
        FullScreenAdViewModel(
            loadFullScreenAdUseCase: FullScreenAdRepository(),
            onLoadSuccess: { [weak self] in
                guard let self = self else { return }
                self.delegate?.rewardedInterstitialAdDidLoad(self)
            },
            onLoadFailure: { [weak self] error in
                guard let self = self else { return }
                self.delegate?.rewardedInterstitialAd(self, didFailWithError: error)
            }
        )
    }()

    public init() {}

    /// Loads a rewarded interstitial for the given placement. Success/failure via ``RewardedInterstitialAdDelegate``.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        viewModel.load(placementId: placementId)
    }

    /// Presents the loaded ad. Skip (enabled after 5s) dismisses without reward; Complete calls didRewardUser then dismisses.
    /// If not loaded, calls delegate with ``SDKAdError/adNotReady``.
    /// - Parameter viewController: View controller to present from.
    public func show(from viewController: UIViewController) {
        guard let payload = viewModel.loadedPayload else {
            delegate?.rewardedInterstitialAd(self, didFailWithError: .adNotReady)
            return
        }
        let callbacks = RewardedAdPresenterCallbacks(
            onShown: { [weak self] in
                guard let self = self else { return }
                self.delegate?.rewardedInterstitialAdDidShow(self)
            },
            onDismissed: { [weak self] in
                guard let self = self else { return }
                self.viewModel.clearPayload()
                self.delegate?.rewardedInterstitialAdDidDismiss(self)
            },
            onClick: nil,
            onReward: { [weak self] reward in
                guard let self = self else { return }
                self.delegate?.rewardedInterstitialAd(self, didRewardUser: reward)
            },
            skipDelaySeconds: skipDelaySeconds
        )
        let vc = RewardedAdPresenterViewController(payload: payload, reward: defaultMockReward, callbacks: callbacks)
        viewController.present(vc, animated: true)
    }
}
