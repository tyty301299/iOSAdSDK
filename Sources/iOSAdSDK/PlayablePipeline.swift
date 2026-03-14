import Foundation

/// Shared validation and load pipeline for playable ads.
/// Same validation as Data layer (ConfigValidator): config, placement, consent; then loads via MockPlayableLoader.
enum PlayablePipeline {
    static func validateAndLoad(
        placementId: String,
        completion: @escaping (Result<URL, SDKAdError>) -> Void
    ) {
        guard let config = SDK.current else {
            DispatchQueue.main.async { completion(.failure(.configMissing)) }
            return
        }
        guard config.placementIds.contains(placementId) else {
            DispatchQueue.main.async { completion(.failure(.invalidPlacement)) }
            return
        }
        guard config.canRequestPersonalizedAds else {
            DispatchQueue.main.async { completion(.failure(.consentRequired)) }
            return
        }
        MockPlayableLoader.shared.load(placementId: placementId) { result in
            DispatchQueue.main.async { completion(result) }
        }
    }
}
