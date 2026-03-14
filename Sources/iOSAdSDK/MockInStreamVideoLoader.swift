import Foundation

/// Loads a mock in-stream video ad after a short delay. No network; returns payload with videoURL and skipAfterSeconds.
final class MockInStreamVideoLoader {
    static let shared = MockInStreamVideoLoader()
    private let delay: TimeInterval = 0.3

    private init() {}

    func load(placementId: String, completion: @escaping (Result<InStreamVideoAdPayload, SDKAdError>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + delay) {
            completion(.success(InStreamVideoAdPayload.default))
        }
    }
}
