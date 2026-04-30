import Foundation

/// Full native ad. Load by placement ID; delegate receives **data only**—no view from SDK.
/// The app renders the ad (e.g. in a feed cell) using `NativeAdData`: headline, body, imageURL, ctaText; open clickURL on tap.
public final class NativeAd {

    /// Delegate for load success (with data) or failure. Weak reference.
    public weak var delegate: NativeAdDelegate?

    private lazy var viewModel: NativeAdViewModel = {
        NativeAdViewModel(
            loadNativeAdUseCase: NativeAdRepository(),
            isBannerVariant: false,
            onLoadSuccess: { [weak self] data in
                guard let self = self else { return }
                self.delegate?.nativeAdDidLoad(self, data: data)
            },
            onLoadFailure: { [weak self] error in
                guard let self = self else { return }
                self.delegate?.nativeAd(self, didFailWithError: error)
            }
        )
    }()

    public init() {}

    /// Loads a native ad for the given placement. On success, delegate receives `nativeAdDidLoad(_:data:)` with `NativeAdData`.
    /// On failure, delegate receives `nativeAd(_:didFailWithError:)`. App is responsible for rendering the data.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        viewModel.load(placementId: placementId)
    }
}
