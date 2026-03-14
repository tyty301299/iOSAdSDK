import Foundation

/// Loads a mock display ad after a short delay. No network; used to prove the display pipeline.
/// Supports banner (320×50) and MREC (300×250) via `AdSize`.
final class MockBannerLoader {
    static let shared = MockBannerLoader()
    private let delay: TimeInterval = 0.3

    private init() {}

    /// Loads with default banner size (backward compatible).
    func load(placementId: String, completion: @escaping (Result<MockAdPayload, SDKAdError>) -> Void) {
        load(placementId: placementId, size: .banner, completion: completion)
    }

    /// Loads with the given ad size; returns payload with matching dimensions.
    func load(placementId: String, size: AdSize, completion: @escaping (Result<MockAdPayload, SDKAdError>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + delay) {
            completion(.success(MockAdPayload.payload(for: size)))
        }
    }
}
