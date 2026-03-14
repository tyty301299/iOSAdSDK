import UIKit

/// In-stream video ad (pre-roll/mid-roll). Load by placement; present from view controller.
/// Mock: placeholder view with Skip (after N seconds) and Complete. Delegate: didLoad, didFail, didStartPlayback, didComplete, didSkip.
public final class InStreamVideoAd {

    /// Delegate for load, playback start, complete, and skip. Weak reference.
    public weak var delegate: InStreamVideoAdDelegate?

    private var loadedPayload: InStreamVideoAdPayload?
    private var isLoading = false

    public init() {}

    /// Loads an in-stream video for the given placement. Success/failure via ``InStreamVideoAdDelegate``.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        guard !isLoading else { return }
        isLoading = true
        InStreamVideoPipeline.validateAndLoad(placementId: placementId) { [weak self] result in
            guard let self = self else { return }
            self.isLoading = false
            switch result {
            case .success(let payload):
                self.loadedPayload = payload
                self.delegate?.inStreamVideoAdDidLoad(self)
            case .failure(let error):
                self.delegate?.inStreamVideoAd(self, didFailWithError: error)
            }
        }
    }

    /// Presents the loaded in-stream video modally. If not loaded, calls delegate with ``SDKAdError/adNotReady``.
    /// Skip button enables after payload's skipAfterSeconds; Complete button or mock duration triggers didComplete.
    /// - Parameter viewController: View controller to present from.
    public func show(from viewController: UIViewController) {
        guard let payload = loadedPayload else {
            delegate?.inStreamVideoAd(self, didFailWithError: .adNotReady)
            return
        }
        let callbacks = InStreamVideoAdPresenterCallbacks(
            onStartPlayback: { [weak self] in
                guard let self = self else { return }
                self.delegate?.inStreamVideoAdDidStartPlayback(self)
            },
            onComplete: { [weak self] in
                guard let self = self else { return }
                self.loadedPayload = nil
                self.delegate?.inStreamVideoAdDidComplete(self)
            },
            onSkip: { [weak self] in
                guard let self = self else { return }
                self.loadedPayload = nil
                self.delegate?.inStreamVideoAdDidSkip(self)
            }
        )
        let vc = InStreamVideoAdViewController(payload: payload, callbacks: callbacks)
        viewController.present(vc, animated: true)
    }
}
