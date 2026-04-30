import Foundation

/// Data layer implementation of LoadInStreamVideoAdUseCaseProtocol. Validates config/placement/consent and loads via mock loader.
final class InStreamVideoAdRepository: LoadInStreamVideoAdUseCaseProtocol {

    private let loader: MockInStreamVideoLoader

    init(loader: MockInStreamVideoLoader = .shared) {
        self.loader = loader
    }

    func execute(
        placementId: String,
        completion: @escaping (Result<InStreamVideoAdPayload, SDKAdError>) -> Void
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
