import UIKit

/// Default mock reward for rewarded ads (amount: 10, type: "coin").
private let defaultMockReward = Reward(amount: 10, type: "coin")

/// Full-screen rewarded ad; user must complete (e.g. tap "Complete") to earn reward. Not skippable.
/// Load with `load(placementId:)`, then `show(from:)` when ready. On Complete, delegate receives `didRewardUser(reward:)` then `didDismiss`.
public final class RewardedAd {

    /// Delegate for load, show, reward, and dismiss. Weak reference.
    public weak var delegate: RewardedAdDelegate?

    private lazy var viewModel: FullScreenAdViewModel = {
        FullScreenAdViewModel(
            loadFullScreenAdUseCase: FullScreenAdRepository(),
            onLoadSuccess: { [weak self] in
                guard let self = self else { return }
                self.delegate?.rewardedAdDidLoad(self)
            },
            onLoadFailure: { [weak self] error in
                guard let self = self else { return }
                self.delegate?.rewardedAd(self, didFailWithError: error)
            }
        )
    }()

    public init() {}

    /// Loads a rewarded ad for the given placement. Success/failure via ``RewardedAdDelegate``.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        viewModel.load(placementId: placementId)
    }

    /// Presents the loaded ad modally. User must tap "Complete" to earn reward; then didRewardUser is called and the ad dismisses.
    /// If not loaded, calls delegate with ``SDKAdError/adNotReady``.
    /// - Parameter viewController: View controller to present from.
    public func show(from viewController: UIViewController) {
        guard let payload = viewModel.loadedPayload else {
            delegate?.rewardedAd(self, didFailWithError: .adNotReady)
            return
        }
        let callbacks = RewardedAdPresenterCallbacks(
            onShown: { [weak self] in
                guard let self = self else { return }
                self.delegate?.rewardedAdDidShow(self)
            },
            onDismissed: { [weak self] in
                guard let self = self else { return }
                self.viewModel.clearPayload()
                self.delegate?.rewardedAdDidDismiss(self)
            },
            onClick: nil,
            onReward: { [weak self] reward in
                guard let self = self else { return }
                self.delegate?.rewardedAd(self, didRewardUser: reward)
            },
            skipDelaySeconds: nil
        )
        let vc = RewardedAdPresenterViewController(payload: payload, reward: defaultMockReward, callbacks: callbacks)
        viewController.present(vc, animated: true)
    }
}
