import Foundation

/// Delegate for playable ad lifecycle: load (with HTTPS URL), fail, or close.
public protocol PlayableAdDelegate: AnyObject {
    /// Playable loaded; URL is HTTPS and safe to load in WKWebView. Sandboxed.
    func playableAdDidLoad(_ ad: PlayableAd, url: URL)
    /// Load failed (e.g. config, placement, consent, or non-HTTPS URL).
    func playableAd(_ ad: PlayableAd, didFailWithError error: SDKAdError)
    /// User closed the playable (e.g. tapped Close button).
    func playableAdDidClose(_ ad: PlayableAd)
}
