import Foundation

/// Mock native ad payloads: full native (default) and lighter native banner variant.
enum NativeAdDataMock {
    /// Full native ad: longer headline, full body, main image.
    static let defaultNative = NativeAdData(
        headline: "Ad Title",
        body: "Ad description text for the native ad. Publishers render this in their own view.",
        imageURL: "https://picsum.photos/600/400?random=4",
        ctaText: "Learn More",
        clickURL: "https://example.com/native-click",
        iconURL: "https://picsum.photos/100/100?random=5",
        advertiserName: "Limo Services Inc."
    )

    /// Native banner: shorter headline, smaller image; same type, lighter content.
    static let defaultNativeBanner = NativeAdData(
        headline: "Check this out",
        body: "Best deals in town.",
        imageURL: "https://picsum.photos/300/150?random=6",
        ctaText: "Get Now",
        clickURL: "https://example.com/native-banner-click",
        iconURL: nil,
        advertiserName: "DealFinder"
    )
}

/// Loads a mock native ad (full or native banner) after a short delay. No network.
final class MockNativeLoader {
    static let shared = MockNativeLoader()
    private let delay: TimeInterval = 0.3

    private init() {}

    /// Loads full native payload.
    func loadNative(placementId: String, completion: @escaping (Result<NativeAdData, SDKAdError>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + delay) {
            completion(.success(NativeAdDataMock.defaultNative))
        }
    }

    /// Loads native banner (lighter) payload.
    func loadNativeBanner(placementId: String, completion: @escaping (Result<NativeAdData, SDKAdError>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + delay) {
            completion(.success(NativeAdDataMock.defaultNativeBanner))
        }
    }
}
