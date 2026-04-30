import Foundation

/// Mock ad payload returned by the in-memory mock (no network).
struct MockAdPayload {
    let imageURL: String
    let clickURL: String
    let width: Int
    let height: Int

    static let defaultBanner = MockAdPayload(
        imageURL: "https://picsum.photos/320/50?random=1",
        clickURL: "https://example.com/click",
        width: 320,
        height: 50
    )

    /// MREC (300×250) mock payload.
    static let defaultMREC = MockAdPayload(
        imageURL: "https://picsum.photos/300/250?random=2",
        clickURL: "https://example.com/click",
        width: 300,
        height: 250
    )

    /// Full-screen (interstitial/app open) mock payload. Same shape as display payload.
    static let defaultFullScreen = MockAdPayload(
        imageURL: "https://picsum.photos/390/844?random=3",
        clickURL: "https://example.com/click",
        width: 768,
        height: 1024
    )

    /// Returns the default payload for the given ad size.
    static func payload(for size: AdSize) -> MockAdPayload {
        switch size {
        case .banner: return defaultBanner
        case .mrec: return defaultMREC
        }
    }
}
