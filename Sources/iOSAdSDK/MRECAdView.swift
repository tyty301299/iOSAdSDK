import UIKit

/// MREC (Medium Rectangle) ad view 300×250. Load with `load(placementId:)` and implement `DisplayAdDelegate` for callbacks.
public class MRECAdView: UIView {

    /// Delegate for load success, failure, and click-through. Weak reference.
    public weak var delegate: DisplayAdDelegate?

    private lazy var viewModel: DisplayAdViewModel = {
        DisplayAdViewModel(
            loadDisplayAdUseCase: DisplayAdRepository(),
            size: .mrec,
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

    /// Loads an MREC (300×250) for the given placement. Success/failure via ``DisplayAdDelegate``.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        viewModel.load(placementId: placementId)
    }

    @objc private func handleTap() {
        guard viewModel.hasLoadedPayload else { return }
        delegate?.displayAdDidReceiveClick(self)
    }
}
