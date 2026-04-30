import Foundation

/// Use case protocol for loading a playable ad.
/// Implemented by Data layer (PlayableAdRepository). Completion is called on main queue.
protocol LoadPlayableAdUseCaseProtocol {
    func execute(
        placementId: String,
        completion: @escaping (Result<URL, SDKAdError>) -> Void
    )
}
