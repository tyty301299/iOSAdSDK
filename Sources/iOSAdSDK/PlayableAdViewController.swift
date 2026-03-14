import UIKit
import WebKit

/// Presents playable ad content in a sandboxed WKWebView.
/// Security: Only HTTPS URLs are loaded. http and custom schemes are rejected.
/// In production, you would additionally validate origin/domain allowlist.
final class PlayableAdViewController: UIViewController {

    private let url: URL
    private let onClose: () -> Void
    private var webView: WKWebView?

    init(url: URL, onClose: @escaping () -> Void) {
        self.url = url
        self.onClose = onClose
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .fullScreen
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let safe = view.safeAreaLayoutGuide

        let close = UIButton(type: .system)
        close.setTitle("Close", for: .normal)
        close.translatesAutoresizingMaskIntoConstraints = false
        close.addTarget(self, action: #selector(handleClose), for: .touchUpInside)
        view.addSubview(close)

        guard isHTTPS(url) else {
            // Do not load non-HTTPS URLs. In production, could call a failure callback.
            let label = UILabel()
            label.text = "Invalid URL (HTTPS only)"
            label.textColor = .secondaryLabel
            label.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(label)
            NSLayoutConstraint.activate([
                close.topAnchor.constraint(equalTo: safe.topAnchor, constant: 8),
                close.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),
                label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            ])
            return
        }

        let config = WKWebViewConfiguration()
        config.processPool = WKProcessPool()
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        self.webView = webView

        NSLayoutConstraint.activate([
            close.topAnchor.constraint(equalTo: safe.topAnchor, constant: 8),
            close.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.topAnchor.constraint(equalTo: close.bottomAnchor, constant: 8),
            webView.bottomAnchor.constraint(equalTo: safe.bottomAnchor),
        ])

        webView.load(URLRequest(url: url))
    }

    /// Only HTTPS URLs are allowed. Rejects http and custom schemes (e.g. mraid:).
    private func isHTTPS(_ url: URL) -> Bool {
        url.scheme?.lowercased() == "https"
    }

    @objc private func handleClose() {
        onClose()
        dismiss(animated: true)
    }
}
