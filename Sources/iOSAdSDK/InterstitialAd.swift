import UIKit

/// Full-screen interstitial ad. Load with `load(placementId:)` or `load(options:)`, then `show(from:)` or `show(options:completion:)` when ready.
/// Delegate receives didLoad, didFail, didShow, didDismiss; optional didReceiveClick.
/// Prefer using ``InterstitialAdProtocol`` and ``SDK/makeInterstitialAd()`` để app chỉ phụ thuộc protocol.
public final class InterstitialAd: InterstitialAdProtocol {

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

    public func load(placementId: String) {
        viewModel.load(placementId: placementId)
    }

    public func load(options: LoadOptions) {
        load(placementId: options.placementId)
    }

    public func show(from viewController: UIViewController) {
        show(options: ShowOptions(viewController: viewController), completion: nil)
    }

    public func show(options: ShowOptions, completion: ((Result<Void, SDKAdError>) -> Void)? = nil) {
        guard let payload = viewModel.loadedPayload else {
            delegate?.interstitialAd(self, didFailWithError: .adNotReady)
            completion?(.failure(.adNotReady))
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
                options.onDismiss?()
                completion?(.success(()))
            },
            onClick: { [weak self] in
                guard let self = self else { return }
                self.delegate?.interstitialAdDidReceiveClick(self)
            }
        )
        let vc = FullScreenAdPresenterViewController(payload: payload, callbacks: callbacks)
        options.viewController.present(vc, animated: options.animated)
    }
}
