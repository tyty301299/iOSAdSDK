import UIKit

/// Callbacks for in-stream video presenter. Called on main queue.
struct InStreamVideoAdPresenterCallbacks {
    var onStartPlayback: () -> Void
    var onComplete: () -> Void
    var onSkip: () -> Void
}

/// Presents a mock in-stream video ad: placeholder view, Skip (enabled after delay), and Complete.
/// Skip and Complete are exposed as @objc for test triggering without waiting.
final class InStreamVideoAdViewController: UIViewController {

    private let payload: InStreamVideoAdPayload
    private var callbacks: InStreamVideoAdPresenterCallbacks?
    private var didNotifyStartPlayback = false

    private weak var skipButton: UIButton?
    private var skipTimer: Timer?
    private var completeTimer: Timer?

    init(payload: InStreamVideoAdPayload, callbacks: InStreamVideoAdPresenterCallbacks) {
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

        let placeholder = UIView()
        placeholder.backgroundColor = .darkGray
        placeholder.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(placeholder)

        let adLabel = UILabel()
        adLabel.text = "Ad"
        adLabel.textColor = .white
        adLabel.font = .systemFont(ofSize: 24, weight: .medium)
        adLabel.translatesAutoresizingMaskIntoConstraints = false
        placeholder.addSubview(adLabel)

        let skip = UIButton(type: .system)
        skip.setTitle("Skip", for: .normal)
        skip.translatesAutoresizingMaskIntoConstraints = false
        skip.isEnabled = false
        skip.addTarget(self, action: #selector(handleSkip), for: .touchUpInside)
        view.addSubview(skip)
        skipButton = skip

        let complete = UIButton(type: .system)
        complete.setTitle("Complete", for: .normal)
        complete.translatesAutoresizingMaskIntoConstraints = false
        complete.addTarget(self, action: #selector(handleComplete), for: .touchUpInside)
        view.addSubview(complete)

        NSLayoutConstraint.activate([
            placeholder.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            placeholder.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            placeholder.topAnchor.constraint(equalTo: safe.topAnchor),
            placeholder.bottomAnchor.constraint(equalTo: skip.topAnchor, constant: -16),
            adLabel.centerXAnchor.constraint(equalTo: placeholder.centerXAnchor),
            adLabel.centerYAnchor.constraint(equalTo: placeholder.centerYAnchor),
            skip.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),
            skip.centerYAnchor.constraint(equalTo: complete.centerYAnchor),
            complete.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 16),
            complete.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -8),
        ])

        startSkipTimer(delay: payload.skipAfterSeconds)
        startCompleteTimer(duration: payload.durationSeconds)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if !didNotifyStartPlayback {
            didNotifyStartPlayback = true
            callbacks?.onStartPlayback()
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        skipTimer?.invalidate()
        skipTimer = nil
        completeTimer?.invalidate()
        completeTimer = nil
    }

    private func startSkipTimer(delay: TimeInterval) {
        guard delay > 0 else {
            skipButton?.isEnabled = true
            return
        }
        skipTimer?.invalidate()
        skipTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            DispatchQueue.main.async { self?.skipButton?.isEnabled = true }
        }
        RunLoop.main.add(skipTimer!, forMode: .common)
    }

    private func startCompleteTimer(duration: TimeInterval) {
        completeTimer?.invalidate()
        completeTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in
            DispatchQueue.main.async { self?.handleComplete() }
        }
        RunLoop.main.add(completeTimer!, forMode: .common)
    }

    @objc(handleComplete) func handleComplete() {
        completeTimer?.invalidate()
        completeTimer = nil
        let onComplete = callbacks?.onComplete
        callbacks = nil
        onComplete?()
        dismiss(animated: true)
    }

    @objc(handleSkip) func handleSkip() {
        skipTimer?.invalidate()
        skipTimer = nil
        completeTimer?.invalidate()
        completeTimer = nil
        let onSkip = callbacks?.onSkip
        callbacks = nil
        onSkip?()
        dismiss(animated: true)
    }
}
