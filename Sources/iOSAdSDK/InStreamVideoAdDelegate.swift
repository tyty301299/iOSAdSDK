import Foundation

/// Delegate for in-stream video ad lifecycle: load, playback started, completed, or skipped.
public protocol InStreamVideoAdDelegate: AnyObject {
    /// Ad finished loading and is ready to show.
    func inStreamVideoAdDidLoad(_ ad: InStreamVideoAd)
    /// Load failed (e.g. config, placement, consent).
    func inStreamVideoAd(_ ad: InStreamVideoAd, didFailWithError error: SDKAdError)
    /// Playback started (e.g. when the ad view is shown).
    func inStreamVideoAdDidStartPlayback(_ ad: InStreamVideoAd)
    /// Ad played to completion (e.g. mock duration reached or user tapped Complete).
    func inStreamVideoAdDidComplete(_ ad: InStreamVideoAd)
    /// User tapped Skip (after skip delay).
    func inStreamVideoAdDidSkip(_ ad: InStreamVideoAd)
}
