import Foundation

/// Loads a mock playable ad URL after a short delay. Returns HTTPS URL only. No network.
/// Playable content must be validated and sandboxed; only HTTPS URLs are used.
final class MockPlayableLoader {
    static let shared = MockPlayableLoader()
    private let delay: TimeInterval = 0.3
    /// Fixed HTTPS URL for mock playable (e.g. mini-game). In production would be returned by backend.
    private let mockPlayableURL = URL(string: "https://example.com/playable")!

    private init() {}

    func load(placementId: String, completion: @escaping (Result<URL, SDKAdError>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + delay) { [mockPlayableURL] in
            completion(.success(mockPlayableURL))
        }
    }
}
