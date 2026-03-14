import UIKit

/// Callbacks for rewarded full-screen presenters. Called on main queue.
/// Use `skipDelaySeconds == nil` for Rewarded (Complete only); use non-nil for Rewarded Interstitial (Skip after delay + Complete).
struct RewardedAdPresenterCallbacks {
    var onShown: () -> Void
    var onDismissed: () -> Void
    var onClick: (() -> Void)?
    /// Called when user taps Complete; then the presenter dismisses. Not called when user taps Skip.
    var onReward: (Reward) -> Void
    /// If nil: no Skip button (rewarded, not skippable). If set: show Skip button, enabled after this many seconds.
    var skipDelaySeconds: TimeInterval?
}

/// Presents a full-screen rewarded mock ad: Complete button only, or Skip (after delay) + Complete.
/// Used by RewardedAd (skipDelaySeconds == nil) and RewardedInterstitialAd (e.g. 5s skip delay).
final class RewardedAdPresenterViewController: UIViewController {

    private let payload: DisplayAdPayload
    private let reward: Reward
    private var callbacks: RewardedAdPresenterCallbacks?
    private var didNotifyShown = false

    /// Skip button; only added when skipDelaySeconds != nil. Enabled after delay.
    private weak var skipButton: UIButton?
    private var skipTimer: Timer?

    init(payload: DisplayAdPayload, reward: Reward, callbacks: RewardedAdPresenterCallbacks) {
        self.payload = payload
        self.reward = reward
        self.callbacks = callbacks
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .fullScreen
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        let safe = view.safeAreaLayoutGuide
        let content = UIView()
        content.backgroundColor = .systemGray4
        content.translatesAutoresizingMaskIntoConstraints = false
        content.isUserInteractionEnabled = true
        content.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleAdTap)))
        view.addSubview(content)

        let titleLabel = UILabel()
        titleLabel.text = "Sample Rewarded Ad"
        titleLabel.font = .systemFont(ofSize: 22, weight: .semibold)
        titleLabel.textColor = .black
        titleLabel.backgroundColor = .clear
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(titleLabel)

        let rewardLabel = UILabel()
        rewardLabel.text = "Tap Complete to get \(reward.amount) \(reward.type)"
        rewardLabel.font = .systemFont(ofSize: 16, weight: .regular)
        rewardLabel.textColor = .darkGray
        rewardLabel.backgroundColor = .clear
        rewardLabel.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(rewardLabel)

        let hintLabel = UILabel()
        hintLabel.text = "Mock ad — add Google Mobile Ads SDK to show real ads"
        hintLabel.font = .systemFont(ofSize: 11, weight: .regular)
        hintLabel.textColor = .gray
        hintLabel.backgroundColor = .clear
        hintLabel.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(hintLabel)

        let complete = UIButton(type: .system)
        complete.setTitle("Complete", for: .normal)
        complete.translatesAutoresizingMaskIntoConstraints = false
        complete.addTarget(self, action: #selector(handleComplete), for: .touchUpInside)
        view.addSubview(complete)

        var constraints: [NSLayoutConstraint] = [
            content.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            content.topAnchor.constraint(equalTo: safe.topAnchor),
            content.bottomAnchor.constraint(equalTo: complete.topAnchor, constant: -16),
            titleLabel.centerXAnchor.constraint(equalTo: content.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: content.centerYAnchor, constant: -28),
            rewardLabel.centerXAnchor.constraint(equalTo: content.centerXAnchor),
            rewardLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            hintLabel.centerXAnchor.constraint(equalTo: content.centerXAnchor),
            hintLabel.topAnchor.constraint(equalTo: rewardLabel.bottomAnchor, constant: 20),
            complete.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            complete.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -8),
        ]

        if let delay = callbacks?.skipDelaySeconds, delay > 0 {
            let skip = UIButton(type: .system)
            skip.setTitle("Skip", for: .normal)
            skip.translatesAutoresizingMaskIntoConstraints = false
            skip.isEnabled = false
            skip.addTarget(self, action: #selector(handleSkip), for: .touchUpInside)
            view.addSubview(skip)
            skipButton = skip
            constraints += [
                skip.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
                skip.centerYAnchor.constraint(equalTo: complete.centerYAnchor),
                complete.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            ]
            startSkipTimer(delay: delay)
        }

        NSLayoutConstraint.activate(constraints)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if !didNotifyShown {
            didNotifyShown = true
            callbacks?.onShown()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !didNotifyShown {
            didNotifyShown = true
            callbacks?.onShown()
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        skipTimer?.invalidate()
        skipTimer = nil
    }

    private func startSkipTimer(delay: TimeInterval) {
        skipTimer?.invalidate()
        skipTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            DispatchQueue.main.async { self?.skipButton?.isEnabled = true }
        }
        RunLoop.main.add(skipTimer!, forMode: .common)
    }

    @objc(handleComplete) func handleComplete() {
        callbacks?.onReward(reward)
        let onDismissed = callbacks?.onDismissed
        callbacks = nil
        onDismissed?()
        dismiss(animated: false, completion: nil)
    }

    @objc(handleSkip) func handleSkip() {
        let onDismissed = callbacks?.onDismissed
        callbacks = nil
        onDismissed?()
        dismiss(animated: false, completion: nil)
    }

    @objc private func handleAdTap() {
        callbacks?.onClick?()
    }
}
