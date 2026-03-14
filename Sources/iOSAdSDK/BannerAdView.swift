import UIKit

/// Banner ad view (320×50). Load with `load(placementId:)` and implement `BannerAdDelegate` for callbacks.
public class BannerAdView: UIView {

    /// Delegate for load success, failure, and click-through. Weak reference.
    public weak var delegate: BannerAdDelegate?

    private lazy var viewModel: DisplayAdViewModel = {
        DisplayAdViewModel(
            loadDisplayAdUseCase: DisplayAdRepository(),
            size: .banner,
            onLoadSuccess: { [weak self] in
                guard let self = self else { return }
                self.delegate?.bannerAdDidLoad(self)
            },
            onLoadFailure: { [weak self] error in
                guard let self = self else { return }
                self.delegate?.bannerAd(self, didFailWithError: error)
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

    /// Loads a banner for the given placement. Success/failure reported via ``BannerAdDelegate``.
    /// Size is 320×50; layout the view accordingly. Requires ``SDK/configure(appId:placementIds:attStatus:consentString:baseURL:verbose:completion:)`` to have been called with this placement ID and valid consent/ATT.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        viewModel.load(placementId: placementId)
    }

    @objc private func handleTap() {
        guard viewModel.hasLoadedPayload else { return }
        delegate?.bannerAdDidReceiveClick(self)
    }
}
