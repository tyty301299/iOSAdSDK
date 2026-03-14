import Foundation

/// Data layer implementation of LoadDisplayAdUseCaseProtocol. Validates config/placement/consent and loads via mock loader.
final class DisplayAdRepository: LoadDisplayAdUseCaseProtocol {

    private let loader: MockBannerLoader

    init(loader: MockBannerLoader = .shared) {
        self.loader = loader
    }

    func execute(
        placementId: String,
        size: AdSize,
        completion: @escaping (Result<DisplayAdPayload, SDKAdError>) -> Void
    ) {
        if let error = ConfigValidator.validate(placementId: placementId) {
            DispatchQueue.main.async { completion(.failure(error)) }
            return
        }
        loader.load(placementId: placementId, size: size) { result in
            let mapped = result.map { Self.mapToDomain($0) }
            DispatchQueue.main.async { completion(mapped) }
        }
    }

    private static func mapToDomain(_ payload: MockAdPayload) -> DisplayAdPayload {
        DisplayAdPayload(
            imageURL: payload.imageURL,
            clickURL: payload.clickURL,
            width: payload.width,
            height: payload.height
        )
    }
}
