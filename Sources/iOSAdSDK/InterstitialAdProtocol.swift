import UIKit

// MARK: - Protocol (public API – app chỉ phụ thuộc protocol)

/// Protocol cho interstitial ad. Dùng ``SDK/makeInterstitialAd()`` để tạo instance.
/// Load với ``load(placementId:)`` hoặc ``load(options:)``; show với ``show(from:)`` hoặc ``show(options:completion:)``.
/// Callback qua delegate hoặc qua completion/onDismiss khi show.
public protocol InterstitialAdProtocol: AnyObject {
    var delegate: InterstitialAdDelegate? { get set }
    /// Load theo placement ID.
    func load(placementId: String)
    /// Load theo options (sau có thể mở rộng extraParams).
    func load(options: LoadOptions)
    /// Show từ view controller (callback qua delegate).
    func show(from viewController: UIViewController)
    /// Show với đầy đủ tham số; onDismiss trong options hoặc completion khi cần callback tại chỗ.
    func show(options: ShowOptions, completion: ((Result<Void, SDKAdError>) -> Void)?)
}
