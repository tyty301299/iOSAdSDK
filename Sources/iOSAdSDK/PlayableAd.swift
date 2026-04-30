import UIKit

/// Playable ad: interactive content (e.g. mini-game) in a sandboxed WKWebView.
/// Load by placement; only HTTPS URLs are loaded. Delegate: didLoad(url:), didFail, didClose.
public final class PlayableAd {

    /// Delegate for load (with URL), failure, and close. Weak reference.
    public weak var delegate: PlayableAdDelegate?

    private lazy var viewModel: PlayableAdViewModel = {
        PlayableAdViewModel(
            loadPlayableAdUseCase: PlayableAdRepository(),
            onLoadSuccess: { [weak self] url in
                guard let self = self else { return }
                self.delegate?.playableAdDidLoad(self, url: url)
            },
            onLoadFailure: { [weak self] error in
                guard let self = self else { return }
                self.delegate?.playableAd(self, didFailWithError: error)
            }
        )
    }()

    public init() {}

    /// Loads a playable for the given placement. On success, delegate receives didLoad with HTTPS URL.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        viewModel.load(placementId: placementId)
    }

    /// Presents the loaded playable modally in a WKWebView. Only HTTPS URLs are loaded.
    /// If not loaded, calls delegate with ``SDKAdError/adNotReady``.
    /// - Parameter viewController: View controller to present from.
    public func show(from viewController: UIViewController) {
        guard let url = viewModel.loadedURL else {
            delegate?.playableAd(self, didFailWithError: .adNotReady)
            return
        }
        let vc = PlayableAdViewController(url: url) { [weak self] in
            guard let self = self else { return }
            self.viewModel.clearURL()
            self.delegate?.playableAdDidClose(self)
        }
        viewController.present(vc, animated: true)
    }
}
