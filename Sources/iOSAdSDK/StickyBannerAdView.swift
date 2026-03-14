import UIKit

/// Sticky banner (320×50) with position top or bottom. Same load pipeline as banner.
/// Set `position` before or after load; host app should apply layout (e.g. auto-layout constraints) so the view is pinned to the top or bottom of the container.
public class StickyBannerAdView: UIView {

    /// Delegate for load success, failure, and click-through. Weak reference.
    public weak var delegate: DisplayAdDelegate?

    /// Where the banner is pinned: top or bottom of the container. Default `.bottom`.
    public var position: StickyPosition = .bottom

    private lazy var viewModel: DisplayAdViewModel = {
        DisplayAdViewModel(
            loadDisplayAdUseCase: DisplayAdRepository(),
            size: .banner,
            onLoadSuccess: { [weak self] in
                guard let self = self else { return }
                self.delegate?.displayAdDidLoad(self)
            },
            onLoadFailure: { [weak self] error in
                guard let self = self else { return }
                self.delegate?.displayAd(self, didFailWithError: error)
            }
        )
    }()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .systemGray5
        isUserInteractionEnabled = true
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .systemGray5
        isUserInteractionEnabled = true
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))
    }

    /// Loads a sticky banner (320×50). Success/failure via ``DisplayAdDelegate``.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        viewModel.load(placementId: placementId)
    }

    @objc private func handleTap() {
        guard viewModel.hasLoadedPayload else { return }
        delegate?.displayAdDidReceiveClick(self)
    }
}
