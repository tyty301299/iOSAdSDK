import Foundation

/// Use case protocol for loading a native ad.
/// Implemented by Data layer (NativeAdRepository). Completion is called on main queue.
protocol LoadNativeAdUseCaseProtocol {
    func execute(
        placementId: String,
        isBannerVariant: Bool,
        completion: @escaping (Result<NativeAdData, SDKAdError>) -> Void
    )
}
