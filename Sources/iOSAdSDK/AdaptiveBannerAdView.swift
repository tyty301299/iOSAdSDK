import UIKit

/// Height-for-width rule: height is 50 for container width < 400 pt, else 90 pt.
/// Width 0 is clamped to 1 for calculation; very large widths use 90. Documented for tests and host app.
private func adaptiveBannerHeight(forContainerWidth width: CGFloat) -> CGFloat {
    let w = max(1, width)
    return w < 400 ? 50 : 90
}

/// Adaptive banner: height depends on container width. Same load pipeline as banner; view applies computed size.
/// Create with a frame or constraints; call `updateHeight(forContainerWidth:)` when container size changes.
public class AdaptiveBannerAdView: UIView {

    /// Delegate for load success, failure, and click-through. Weak reference.
    public weak var delegate: DisplayAdDelegate?

    private let adLabel = UILabel()

    private lazy var viewModel: DisplayAdViewModel = {
        DisplayAdViewModel(
            loadDisplayAdUseCase: DisplayAdRepository(),
            size: .banner,
            onLoadSuccess: { [weak self] in
                guard let self = self else { return }
                self.updateVisualsToLoaded()
                self.updateHeight(forContainerWidth: self.bounds.width)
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
        
        adLabel.text = "Adaptive Ad (Mock)"
        adLabel.font = .systemFont(ofSize: 14, weight: .bold)
        adLabel.textColor = .secondaryLabel
        adLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(adLabel)
        
        NSLayoutConstraint.activate([
            adLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            adLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    /// Returns the recommended height for the given container width. Rule: 50 pt for width < 400, 90 pt otherwise.
    /// - Parameter width: Container width in points.
    /// - Returns: Height in points (50 or 90).
    public static func height(forContainerWidth width: CGFloat) -> CGFloat {
        adaptiveBannerHeight(forContainerWidth: width)
    }

    /// Updates this view's height to match the adaptive rule for the given container width.
    /// - Parameter width: Current container width in points.
    public func updateHeight(forContainerWidth width: CGFloat) {
        let h = Self.height(forContainerWidth: width)
        var f = frame
        f.size.height = h
        frame = f
    }

    /// Loads an adaptive banner (same creative as 320×50; size applied via ``updateHeight(forContainerWidth:)``). Success/failure via ``DisplayAdDelegate``.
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
        adLabel.text = "Sample Adaptive Ad · Tap test"
        adLabel.textColor = .label
        layer.borderColor = UIColor.systemBlue.cgColor
        layer.borderWidth = 1
    }
}
