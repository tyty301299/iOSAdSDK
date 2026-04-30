import Foundation

/// Immutable data for a native ad. SDK provides **data only**—no built-in view.
/// The app renders the ad (e.g. in a feed cell) using headline, body, imageURL, ctaText, and opens clickURL on tap.
/// Used for both full native and native banner; native banner typically has shorter/smaller asset variants.
public struct NativeAdData: Sendable {
    public let headline: String
    public let body: String
    public let imageURL: String
    public let ctaText: String
    public let clickURL: String
    /// Optional icon image URL (e.g. advertiser icon).
    public let iconURL: String?
    /// Optional advertiser name for attribution.
    public let advertiserName: String?

    /// Creates native ad data for the app to render.
    /// - Parameters:
    ///   - headline: Main headline text.
    ///   - body: Body/description text.
    ///   - imageURL: Main image URL (string).
    ///   - ctaText: Call-to-action button label.
    ///   - clickURL: URL to open when the user taps the ad or CTA.
    ///   - iconURL: Optional icon/image URL (e.g. advertiser icon).
    ///   - advertiserName: Optional advertiser name for attribution.
    public init(
        headline: String,
        body: String,
        imageURL: String,
        ctaText: String,
        clickURL: String,
        iconURL: String? = nil,
        advertiserName: String? = nil
    ) {
        self.headline = headline
        self.body = body
        self.imageURL = imageURL
        self.ctaText = ctaText
        self.clickURL = clickURL
        self.iconURL = iconURL
        self.advertiserName = advertiserName
    }
}
