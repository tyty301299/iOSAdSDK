import Foundation

/// Mock ad payload returned by the in-memory mock (no network).
struct MockAdPayload {
    let imageURL: String
    let clickURL: String
    let width: Int
    let height: Int

    static let defaultBanner = MockAdPayload(
        imageURL: "https://example.com/mock-banner.png",
        clickURL: "https://example.com/click",
        width: 320,
        height: 50
    )

    /// MREC (300×250) mock payload.
    static let defaultMREC = MockAdPayload(
        imageURL: "https://example.com/mock-mrec.png",
        clickURL: "https://example.com/click",
        width: 300,
        height: 250
    )

    /// Full-screen (interstitial/app open) mock payload. Same shape as display payload.
    static let defaultFullScreen = MockAdPayload(
        imageURL: "https://example.com/mock-interstitial.png",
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
