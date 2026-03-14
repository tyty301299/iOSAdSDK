import Foundation

/// Use case protocol for loading a display ad (banner, MREC, adaptive, sticky).
/// Implemented by Data layer (DisplayAdRepository). Completion is called on main queue.
protocol LoadDisplayAdUseCaseProtocol {
    func execute(
        placementId: String,
        size: AdSize,
        completion: @escaping (Result<DisplayAdPayload, SDKAdError>) -> Void
    )
}
