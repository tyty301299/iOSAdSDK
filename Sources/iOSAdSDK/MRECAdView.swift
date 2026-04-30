import UIKit

/// MREC (Medium Rectangle) ad view 300×250. Load with `load(placementId:)` and implement `DisplayAdDelegate` for callbacks.
public class MRECAdView: UIView {

    /// Delegate for load success, failure, and click-through. Weak reference.
    public weak var delegate: DisplayAdDelegate?

    private let adLabel = UILabel()
    private let shimmerView = ShimmerView()

    private lazy var viewModel: DisplayAdViewModel = {
        DisplayAdViewModel(
            loadDisplayAdUseCase: DisplayAdRepository(),
            size: .mrec,
            onLoadSuccess: { [weak self] in
                guard let self = self else { return }
                self.updateVisualsToLoaded()
                self.delegate?.displayAdDidLoad(self)
            },
            onLoadFailure: { [weak self] error in
                guard let self = self else { return }
                self.shimmerView.stopAnimating()
                self.shimmerView.isHidden = true
                self.adLabel.isHidden = false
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
        
        adLabel.text = "MREC Ad (Mock)"
        adLabel.font = .systemFont(ofSize: 16, weight: .bold)
        adLabel.textColor = .secondaryLabel
        adLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(adLabel)
        
        shimmerView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(shimmerView)
        shimmerView.isHidden = true
        
        NSLayoutConstraint.activate([
            adLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            adLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            
            shimmerView.topAnchor.constraint(equalTo: topAnchor),
            shimmerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            shimmerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            shimmerView.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }

    /// Loads an MREC (300×250) for the given placement. Success/failure via ``DisplayAdDelegate``.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        adLabel.isHidden = true
        shimmerView.isHidden = false
        shimmerView.startAnimating()
        viewModel.load(placementId: placementId)
    }

    @objc private func handleTap() {
        guard viewModel.hasLoadedPayload else { return }
        delegate?.displayAdDidReceiveClick(self)
    }

    private func updateVisualsToLoaded() {
        shimmerView.stopAnimating()
        shimmerView.isHidden = true
        adLabel.isHidden = false
        backgroundColor = .systemGray4
        adLabel.text = "Sample MREC Ad · Tap test"
        adLabel.textColor = .label
        layer.borderColor = UIColor.systemBlue.cgColor
        layer.borderWidth = 1
    }
}
