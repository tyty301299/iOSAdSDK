import Foundation

/// Use case protocol for loading a full-screen ad (interstitial, app open).
/// Implemented by Data layer (FullScreenAdRepository). Completion is called on main queue.
protocol LoadFullScreenAdUseCaseProtocol {
    func execute(
        placementId: String,
        completion: @escaping (Result<DisplayAdPayload, SDKAdError>) -> Void
    )
}
