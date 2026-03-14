import UIKit

/// Full-screen interstitial ad. Load with `load(placementId:)`, then `show(from:)` when ready.
/// Delegate receives didLoad, didFail, didShow, didDismiss; optional didReceiveClick.
public final class InterstitialAd {

    /// Delegate for load, show, dismiss, and click. Weak reference.
    public weak var delegate: InterstitialAdDelegate?

    private lazy var viewModel: FullScreenAdViewModel = {
        FullScreenAdViewModel(
            loadFullScreenAdUseCase: FullScreenAdRepository(),
            onLoadSuccess: { [weak self] in
                guard let self = self else { return }
                self.delegate?.interstitialAdDidLoad(self)
            },
            onLoadFailure: { [weak self] error in
                guard let self = self else { return }
                self.delegate?.interstitialAd(self, didFailWithError: error)
            }
        )
    }()

    public init() {}

    /// Loads an interstitial for the given placement. Success/failure via ``InterstitialAdDelegate``.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        viewModel.load(placementId: placementId)
    }

    /// Presents the loaded ad modally from the given view controller. If not loaded, calls delegate with ``SDKAdError/adNotReady``.
    /// - Parameter viewController: View controller to present from (e.g. current screen).
    public func show(from viewController: UIViewController) {
        guard let payload = viewModel.loadedPayload else {
            delegate?.interstitialAd(self, didFailWithError: .adNotReady)
            return
        }
        let callbacks = FullScreenAdPresenterCallbacks(
            onShown: { [weak self] in
                guard let self = self else { return }
                self.delegate?.interstitialAdDidShow(self)
            },
            onDismissed: { [weak self] in
                guard let self = self else { return }
                self.viewModel.clearPayload()
                self.delegate?.interstitialAdDidDismiss(self)
            },
            onClick: { [weak self] in
                guard let self = self else { return }
                self.delegate?.interstitialAdDidReceiveClick(self)
            }
        )
        let vc = FullScreenAdPresenterViewController(payload: payload, callbacks: callbacks)
        viewController.present(vc, animated: true)
    }
}
