import Foundation

/// Native banner ad (lighter/smaller variant). Load by placement ID; delegate receives **data only**—no view from SDK.
/// Same pattern as `NativeAd` but returns a native-banner payload (e.g. shorter headline, smaller image). App renders the data.
public final class NativeBannerAd {

    /// Delegate for load success (with data) or failure. Weak reference.
    public weak var delegate: NativeBannerAdDelegate?

    private lazy var viewModel: NativeAdViewModel = {
        NativeAdViewModel(
            loadNativeAdUseCase: NativeAdRepository(),
            isBannerVariant: true,
            onLoadSuccess: { [weak self] data in
                guard let self = self else { return }
                self.delegate?.nativeBannerAdDidLoad(self, data: data)
            },
            onLoadFailure: { [weak self] error in
                guard let self = self else { return }
                self.delegate?.nativeBannerAd(self, didFailWithError: error)
            }
        )
    }()

    public init() {}

    /// Loads a native banner ad for the given placement. On success, delegate receives `nativeBannerAdDidLoad(_:data:)` with `NativeAdData`.
    /// On failure, delegate receives `nativeBannerAd(_:didFailWithError:)`. App is responsible for rendering the data.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        viewModel.load(placementId: placementId)
    }
}
