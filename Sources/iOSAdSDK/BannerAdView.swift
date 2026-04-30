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
                self.updateVisualsToLoaded()
                self.delegate?.bannerAdDidLoad(self)
            },
            onLoadFailure: { [weak self] error in
                guard let self = self else { return }
                self.shimmerView.stopAnimating()
                self.shimmerView.isHidden = true
                self.adLabel.isHidden = false
                self.adLabel.text = "Load Failed"
                self.delegate?.bannerAd(self, didFailWithError: error)
            }
        )
    }()

    private let adLabel = UILabel()
    private let shimmerView = ShimmerView()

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
        
        adLabel.text = "Banner Ad (Mock)"
        adLabel.font = .systemFont(ofSize: 14, weight: .bold)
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

    /// Loads a banner for the given placement. Success/failure reported via ``BannerAdDelegate``.
    /// Size is 320×50; layout the view accordingly. Requires ``SDK/configure(appId:placementIds:attStatus:consentString:baseURL:verbose:completion:)`` to have been called with this placement ID and valid consent/ATT.
    /// - Parameter placementId: Placement ID from your configured list.
    public func load(placementId: String) {
        adLabel.isHidden = true
        shimmerView.isHidden = false
        shimmerView.startAnimating()
        viewModel.load(placementId: placementId)
    }

    @objc private func handleTap() {
        guard viewModel.hasLoadedPayload else { return }
        delegate?.bannerAdDidReceiveClick(self)
    }

    internal func updateVisualsToLoaded() {
        shimmerView.stopAnimating()
        shimmerView.isHidden = true
        adLabel.isHidden = false
        backgroundColor = .systemGray4
        adLabel.text = "Sample Banner Ad · Tap test"
        adLabel.textColor = .label
        layer.borderColor = UIColor.systemBlue.cgColor
        layer.borderWidth = 1
    }
}
