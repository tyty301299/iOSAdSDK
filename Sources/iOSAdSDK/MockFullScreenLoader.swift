import Foundation

/// Loads a mock full-screen ad (interstitial/app open) after a short delay. No network.
final class MockFullScreenLoader {
    static let shared = MockFullScreenLoader()
    private let delay: TimeInterval = 0.3

    private init() {}

    func load(placementId: String, completion: @escaping (Result<MockAdPayload, SDKAdError>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + delay) {
            completion(.success(MockAdPayload.defaultFullScreen))
        }
    }
}
