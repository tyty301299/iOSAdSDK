import UIKit

/// Full-screen app open ad. Load with `load(placementId:)`; show with `show(from:)` or call `checkAndShowIfNeeded(from:)` from app lifecycle (e.g. sceneDidBecomeActive).
/// Frequency cap: by default at most once per 4 hours; configure ``minIntervalBetweenShows`` to change.
public final class AppOpenAd {

    /// Shared instance for use with `checkAndShowIfNeeded(from:)` from app/scene lifecycle.
    public static let shared = AppOpenAd()

    /// Minimum time between showing app open ads. Default 4 hours. Reduce for tests if needed.
    public static var minIntervalBetweenShows: TimeInterval = 4 * 3600

    /// Delegate for load, show, dismiss, and click. Weak reference.
    public weak var delegate: AppOpenAdDelegate?

    private lazy var viewModel: FullScreenAdViewModel = {
        FullScreenAdViewModel(
            loadFullScreenAdUseCase: FullScreenAdRepository(),
            onLoadSuccess: { [weak self] in
                guard let self = self else { return }
                self.delegate?.appOpenAdDidLoad(self)
            },
            onLoadFailure: { [weak self] error in
                guard let self = self else { return }
                self.delegate?.appOpenAd(self, didFailWithError: error)
            }
        )
    }()

    public init() {}

    /// Loads an app open ad for the given placement. Success/failure via ``AppOpenAdDelegate``.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        viewModel.load(placementId: placementId)
    }

    /// Presents the loaded ad if frequency cap allows. Call from `applicationDidBecomeActive` or `sceneDidBecomeActive`.
    /// If ad is not loaded or cap has not elapsed, does nothing (or notifies delegate with ``SDKAdError/frequencyCapped`` when skipped due to cap).
    /// - Parameter viewController: Root view controller to present from (e.g. window root).
    public func checkAndShowIfNeeded(from viewController: UIViewController) {
        guard viewModel.loadedPayload != nil else { return }
        if !canShowByFrequencyCap() {
            delegate?.appOpenAd(self, didFailWithError: .frequencyCapped)
            return
        }
        show(from: viewController)
    }

    /// Presents the loaded ad modally. If not loaded, calls delegate with ``SDKAdError/adNotReady``.
    /// - Parameter viewController: View controller to present from.
    public func show(from viewController: UIViewController) {
        guard let payload = viewModel.loadedPayload else {
            delegate?.appOpenAd(self, didFailWithError: .adNotReady)
            return
        }
        AppOpenFrequencyStore.recordShown()
        let callbacks = FullScreenAdPresenterCallbacks(
            onShown: { [weak self] in
                guard let self = self else { return }
                self.delegate?.appOpenAdDidShow(self)
            },
            onDismissed: { [weak self] in
                guard let self = self else { return }
                self.viewModel.clearPayload()
                self.delegate?.appOpenAdDidDismiss(self)
            },
            onClick: { [weak self] in
                guard let self = self else { return }
                self.delegate?.appOpenAdDidReceiveClick(self)
            }
        )
        let vc = FullScreenAdPresenterViewController(payload: payload, callbacks: callbacks)
        viewController.present(vc, animated: true)
    }

    private func canShowByFrequencyCap() -> Bool {
        guard let last = AppOpenFrequencyStore.lastShownDate() else { return true }
        return Date().timeIntervalSince(last) >= Self.minIntervalBetweenShows
    }
}
