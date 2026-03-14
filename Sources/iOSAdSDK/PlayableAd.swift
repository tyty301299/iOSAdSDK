import UIKit

/// Playable ad: interactive content (e.g. mini-game) in a sandboxed WKWebView.
/// Load by placement; only HTTPS URLs are loaded. Delegate: didLoad(url:), didFail, didClose.
public final class PlayableAd {

    /// Delegate for load (with URL), failure, and close. Weak reference.
    public weak var delegate: PlayableAdDelegate?

    private var loadedURL: URL?
    private var isLoading = false

    public init() {}

    /// Loads a playable for the given placement. On success, delegate receives didLoad with HTTPS URL.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        guard !isLoading else { return }
        isLoading = true
        PlayablePipeline.validateAndLoad(placementId: placementId) { [weak self] result in
            guard let self = self else { return }
            self.isLoading = false
            switch result {
            case .success(let url):
                self.loadedURL = url
                self.delegate?.playableAdDidLoad(self, url: url)
            case .failure(let error):
                self.delegate?.playableAd(self, didFailWithError: error)
            }
        }
    }

    /// Presents the loaded playable modally in a WKWebView. Only HTTPS URLs are loaded.
    /// If not loaded, calls delegate with ``SDKAdError/adNotReady``.
    /// - Parameter viewController: View controller to present from.
    public func show(from viewController: UIViewController) {
        guard let url = loadedURL else {
            delegate?.playableAd(self, didFailWithError: .adNotReady)
            return
        }
        let vc = PlayableAdViewController(url: url) { [weak self] in
            guard let self = self else { return }
            self.loadedURL = nil
            self.delegate?.playableAdDidClose(self)
        }
        viewController.present(vc, animated: true)
    }
}
