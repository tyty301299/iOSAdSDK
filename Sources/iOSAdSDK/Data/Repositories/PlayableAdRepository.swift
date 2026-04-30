import Foundation

/// Data layer implementation of LoadPlayableAdUseCaseProtocol. Validates config/placement/consent and loads via mock loader.
final class PlayableAdRepository: LoadPlayableAdUseCaseProtocol {

    private let loader: MockPlayableLoader

    init(loader: MockPlayableLoader = .shared) {
        self.loader = loader
    }

    func execute(
        placementId: String,
        completion: @escaping (Result<URL, SDKAdError>) -> Void
    ) {
        if let error = ConfigValidator.validate(placementId: placementId) {
            DispatchQueue.main.async { completion(.failure(error)) }
            return
        }
        loader.load(placementId: placementId) { result in
            DispatchQueue.main.async { completion(result) }
        }
    }
}
