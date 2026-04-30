import UIKit

/// Sticky banner (320×50) with position top or bottom. Same load pipeline as banner.
/// Set `position` before or after load; host app should apply layout (e.g. auto-layout constraints) so the view is pinned to the top or bottom of the container.
public class StickyBannerAdView: UIView {

    /// Delegate for load success, failure, and click-through. Weak reference.
    public weak var delegate: DisplayAdDelegate?

    /// Where the banner is pinned: top or bottom of the container. Default `.bottom`.
    public var position: StickyPosition = .bottom

    private let adLabel = UILabel()

    private lazy var viewModel: DisplayAdViewModel = {
        DisplayAdViewModel(
            loadDisplayAdUseCase: DisplayAdRepository(),
            size: .banner,
            onLoadSuccess: { [weak self] in
                guard let self = self else { return }
                self.updateVisualsToLoaded()
                self.delegate?.displayAdDidLoad(self)
            },
            onLoadFailure: { [weak self] error in
                guard let self = self else { return }
                self.adLabel.text = "Load Failed"
                self.delegate?.displayAd(self, didFailWithError: error)
            }
        )
    }()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        backgroundColor = .systemGray5
        isUserInteractionEnabled = true
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))
        
        adLabel.text = "Sticky Ad (Mock)"
        adLabel.font = .systemFont(ofSize: 14, weight: .bold)
        adLabel.textColor = .secondaryLabel
        adLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(adLabel)
        
        NSLayoutConstraint.activate([
            adLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            adLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    /// Loads a sticky banner (320×50). Success/failure via ``DisplayAdDelegate``.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        adLabel.text = "Loading Ad..."
        viewModel.load(placementId: placementId)
    }

    @objc private func handleTap() {
        guard viewModel.hasLoadedPayload else { return }
        delegate?.displayAdDidReceiveClick(self)
    }

    private func updateVisualsToLoaded() {
        backgroundColor = .systemGray4
        adLabel.text = "Sample Sticky Ad · Tap test"
        adLabel.textColor = .label
        layer.borderColor = UIColor.systemBlue.cgColor
        layer.borderWidth = 1
    }
}
