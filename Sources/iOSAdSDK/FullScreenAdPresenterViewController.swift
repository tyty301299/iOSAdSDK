import UIKit

/// Callbacks for the shared full-screen ad presenter (interstitial/app open). Called on main queue.
struct FullScreenAdPresenterCallbacks {
    var onShown: () -> Void
    var onDismissed: () -> Void
    var onClick: (() -> Void)?
}

/// Presents a full-screen mock ad with close button and optional tap-for-click. Used by Interstitial and App Open.
final class FullScreenAdPresenterViewController: UIViewController {

    private let payload: DisplayAdPayload
    private var callbacks: FullScreenAdPresenterCallbacks?
    private var didNotifyShown = false

    init(payload: DisplayAdPayload, callbacks: FullScreenAdPresenterCallbacks) {
        self.payload = payload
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
        titleLabel.text = "Sample Interstitial Ad"
        titleLabel.font = .systemFont(ofSize: 22, weight: .semibold)
        titleLabel.textColor = .black
        titleLabel.backgroundColor = .clear
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(titleLabel)

        let tapLabel = UILabel()
        tapLabel.text = "Tap anywhere to test click"
        tapLabel.font = .systemFont(ofSize: 16, weight: .regular)
        tapLabel.textColor = .darkGray
        tapLabel.backgroundColor = .clear
        tapLabel.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(tapLabel)

        let hintLabel = UILabel()
        hintLabel.text = "Mock ad — add Google Mobile Ads SDK to show real ads"
        hintLabel.font = .systemFont(ofSize: 11, weight: .regular)
        hintLabel.textColor = .gray
        hintLabel.backgroundColor = .clear
        hintLabel.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(hintLabel)

        let close = UIButton(type: .system)
        close.setTitle("Close", for: .normal)
        close.translatesAutoresizingMaskIntoConstraints = false
        close.addTarget(self, action: #selector(handleClose), for: .touchUpInside)
        view.addSubview(close)

        NSLayoutConstraint.activate([
            content.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            content.topAnchor.constraint(equalTo: safe.topAnchor),
            content.bottomAnchor.constraint(equalTo: close.topAnchor, constant: -16),
            titleLabel.centerXAnchor.constraint(equalTo: content.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: content.centerYAnchor, constant: -28),
            tapLabel.centerXAnchor.constraint(equalTo: content.centerXAnchor),
            tapLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            hintLabel.centerXAnchor.constraint(equalTo: content.centerXAnchor),
            hintLabel.topAnchor.constraint(equalTo: tapLabel.bottomAnchor, constant: 20),
            close.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            close.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -8),
        ])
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
    }

    @objc(handleClose) private func handleClose() {
        let onDismissed = callbacks?.onDismissed
        callbacks = nil
        onDismissed?()
        dismiss(animated: false, completion: nil)
    }

    @objc private func handleAdTap() {
        callbacks?.onClick?()
    }
}
