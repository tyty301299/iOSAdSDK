import UIKit

/// Shared delegate for display ad load and click events (MREC, Adaptive, Sticky).
/// Banner uses ``BannerAdDelegate`` for backward compatibility.
public protocol DisplayAdDelegate: AnyObject {
    /// Ad finished loading and is ready to display.
    /// - Parameter view: The display ad view that loaded (MREC, Adaptive, or Sticky).
    func displayAdDidLoad(_ view: UIView)
    /// Ad load failed.
    /// - Parameters:
    ///   - view: The display ad view that failed.
    ///   - error: The error (e.g. noFill, networkError, configMissing).
    func displayAd(_ view: UIView, didFailWithError error: SDKAdError)
    /// User tapped the ad (click-through).
    /// - Parameter view: The display ad view that was clicked.
    func displayAdDidReceiveClick(_ view: UIView)
}
