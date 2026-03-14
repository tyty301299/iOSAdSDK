import XCTest
import UIKit
@testable import iOSAdSDK

// MARK: - Phase 6 Tests: In-stream Video & Playable (mock only)
//
// In-stream: load success/failure (config, placement, consent); show → didStartPlayback;
// skip → didSkip; complete → didComplete. Skip/complete triggered via @objc for fast tests.
// Playable: load success → didLoad with HTTPS URL; load failure (same errors); show and close → didClose.
// Security: playable only loads HTTPS; assert URL scheme.

final class Phase6Tests: XCTestCase {

    private let inStreamPlacementId = "instream-video-1"
    private let playablePlacementId = "playable-1"

    override func setUp() {
        super.setUp()
        SDK.configure(
            appId: "test-app",
            placementIds: ["banner-1", "instream-video-1", "playable-1"],
            attStatus: .authorized,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
    }

    // MARK: - In-stream load

    func testInStreamLoadSuccessInvokesDelegate() {
        let exp = expectation(description: "instream load success")
        let ad = InStreamVideoAd()
        let delegate = TestInStreamVideoAdDelegate(
            onLoad: { exp.fulfill() },
            onFailure: { _ in XCTFail("Expected success") }
        )
        ad.delegate = delegate
        ad.load(placementId: inStreamPlacementId)
        wait(for: [exp], timeout: 2.0)
    }

    func testInStreamLoadFailureInvalidPlacement() {
        let exp = expectation(description: "instream load failure invalid placement")
        let ad = InStreamVideoAd()
        let delegate = TestInStreamVideoAdDelegate(
            onLoad: { XCTFail("Expected failure") },
            onFailure: { error in
                if case .invalidPlacement = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: "nonexistent")
        wait(for: [exp], timeout: 1.0)
    }

    func testInStreamLoadConfigMissing() {
        SDK.resetForTesting()
        let exp = expectation(description: "instream config missing")
        let ad = InStreamVideoAd()
        let delegate = TestInStreamVideoAdDelegate(
            onLoad: { XCTFail("Expected configMissing") },
            onFailure: { error in
                if case .configMissing = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: inStreamPlacementId)
        wait(for: [exp], timeout: 1.0)
    }

    func testInStreamLoadConsentRequired() {
        SDK.configure(
            appId: "test-app",
            placementIds: [inStreamPlacementId],
            attStatus: .denied,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
        let exp = expectation(description: "instream consent required")
        let ad = InStreamVideoAd()
        let delegate = TestInStreamVideoAdDelegate(
            onLoad: { XCTFail("Expected consentRequired") },
            onFailure: { error in
                if case .consentRequired = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: inStreamPlacementId)
        wait(for: [exp], timeout: 1.0)
    }

    // MARK: - In-stream show and skip

    func testInStreamShowBeforeLoadInvokesAdNotReady() {
        let exp = expectation(description: "instream show before load adNotReady")
        let ad = InStreamVideoAd()
        let delegate = TestInStreamVideoAdDelegate(
            onLoad: {},
            onFailure: { error in
                if case .adNotReady = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        let vc = UIViewController()
        ad.show(from: vc)
        wait(for: [exp], timeout: 0.5)
    }

    func testInStreamShowAndSkipDidStartPlaybackAndDidSkip() {
        let loadExp = expectation(description: "instream loaded")
        let startExp = expectation(description: "instream didStartPlayback")
        let skipExp = expectation(description: "instream didSkip")
        let ad = InStreamVideoAd()
        let delegate = TestInStreamVideoAdDelegate(
            onLoad: { loadExp.fulfill() },
            onFailure: { _ in XCTFail("Unexpected failure") },
            onStartPlayback: { startExp.fulfill() },
            onComplete: { XCTFail("Expected skip, not complete") },
            onSkip: { skipExp.fulfill() }
        )
        ad.delegate = delegate
        ad.load(placementId: inStreamPlacementId)
        wait(for: [loadExp], timeout: 2.0)

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        ad.show(from: root)
        RunLoop.current.run(until: Date().addingTimeInterval(0.2))

        let presentedVC = root.presentedViewController as? InStreamVideoAdViewController
        XCTAssertNotNil(presentedVC)
        presentedVC?.beginAppearanceTransition(true, animated: false)
        presentedVC?.endAppearanceTransition()
        wait(for: [startExp], timeout: 1.0)

        presentedVC?.perform(Selector(("handleSkip")))
        wait(for: [skipExp], timeout: 1.0)
    }

    func testInStreamShowAndCompleteDidStartPlaybackAndDidComplete() {
        let loadExp = expectation(description: "instream loaded")
        let startExp = expectation(description: "instream didStartPlayback")
        let completeExp = expectation(description: "instream didComplete")
        let ad = InStreamVideoAd()
        let delegate = TestInStreamVideoAdDelegate(
            onLoad: { loadExp.fulfill() },
            onFailure: { _ in XCTFail("Unexpected failure") },
            onStartPlayback: { startExp.fulfill() },
            onComplete: { completeExp.fulfill() },
            onSkip: { XCTFail("Expected complete, not skip") }
        )
        ad.delegate = delegate
        ad.load(placementId: inStreamPlacementId)
        wait(for: [loadExp], timeout: 2.0)

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        ad.show(from: root)
        RunLoop.current.run(until: Date().addingTimeInterval(0.2))

        let presentedVC = root.presentedViewController as? InStreamVideoAdViewController
        XCTAssertNotNil(presentedVC)
        presentedVC?.beginAppearanceTransition(true, animated: false)
        presentedVC?.endAppearanceTransition()
        wait(for: [startExp], timeout: 1.0)

        presentedVC?.perform(Selector(("handleComplete")))
        wait(for: [completeExp], timeout: 1.0)
    }

    // MARK: - Playable load

    func testPlayableLoadSuccessInvokesDelegateWithHTTPSURL() {
        let exp = expectation(description: "playable load success")
        var receivedURL: URL?
        let ad = PlayableAd()
        let delegate = TestPlayableAdDelegate(
            onLoad: { _, url in
                receivedURL = url
                exp.fulfill()
            },
            onFailure: { _ in XCTFail("Expected success") }
        )
        ad.delegate = delegate
        ad.load(placementId: playablePlacementId)
        wait(for: [exp], timeout: 2.0)
        XCTAssertNotNil(receivedURL)
        XCTAssertEqual(receivedURL?.scheme?.lowercased(), "https")
    }

    func testPlayableLoadFailureInvalidPlacement() {
        let exp = expectation(description: "playable load failure invalid placement")
        let ad = PlayableAd()
        let delegate = TestPlayableAdDelegate(
            onLoad: { _, _ in XCTFail("Expected failure") },
            onFailure: { error in
                if case .invalidPlacement = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: "nonexistent")
        wait(for: [exp], timeout: 1.0)
    }

    func testPlayableLoadConfigMissing() {
        SDK.resetForTesting()
        let exp = expectation(description: "playable config missing")
        let ad = PlayableAd()
        let delegate = TestPlayableAdDelegate(
            onLoad: { _, _ in XCTFail("Expected configMissing") },
            onFailure: { error in
                if case .configMissing = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: playablePlacementId)
        wait(for: [exp], timeout: 1.0)
    }

    func testPlayableLoadConsentRequired() {
        SDK.configure(
            appId: "test-app",
            placementIds: [playablePlacementId],
            attStatus: .denied,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
        let exp = expectation(description: "playable consent required")
        let ad = PlayableAd()
        let delegate = TestPlayableAdDelegate(
            onLoad: { _, _ in XCTFail("Expected consentRequired") },
            onFailure: { error in
                if case .consentRequired = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: playablePlacementId)
        wait(for: [exp], timeout: 1.0)
    }

    // MARK: - Playable show and close

    func testPlayableShowBeforeLoadInvokesAdNotReady() {
        let exp = expectation(description: "playable show before load adNotReady")
        let ad = PlayableAd()
        let delegate = TestPlayableAdDelegate(
            onLoad: { _, _ in },
            onFailure: { error in
                if case .adNotReady = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        let vc = UIViewController()
        ad.show(from: vc)
        wait(for: [exp], timeout: 0.5)
    }

    func testPlayableShowAndCloseDidClose() {
        let loadExp = expectation(description: "playable loaded")
        let closeExp = expectation(description: "playable didClose")
        let ad = PlayableAd()
        let delegate = TestPlayableAdDelegate(
            onLoad: { _, url in
                XCTAssertEqual(url.scheme?.lowercased(), "https")
                loadExp.fulfill()
            },
            onFailure: { _ in XCTFail("Unexpected failure") },
            onClose: { closeExp.fulfill() }
        )
        ad.delegate = delegate
        ad.load(placementId: playablePlacementId)
        wait(for: [loadExp], timeout: 2.0)

        let window = UIWindow()
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        ad.show(from: root)

        let presentedVC = root.presentedViewController as? PlayableAdViewController
        XCTAssertNotNil(presentedVC)
        presentedVC?.perform(Selector(("handleClose")))
        wait(for: [closeExp], timeout: 1.0)
    }

    /// PlayableAdViewController must not load non-HTTPS URLs (security: HTTPS only).
    func testPlayableViewControllerRejectsNonHTTPSURL() {
        let httpURL = URL(string: "http://example.com/playable")!
        let vc = PlayableAdViewController(url: httpURL) { }
        vc.loadViewIfNeeded()
        // VC should not load the URL in a WebView; it shows "Invalid URL (HTTPS only)" instead.
        // We can't easily access the webView's URL, but we can assert the VC didn't load by
        // checking that no WKWebView request was made. The implementation only adds WKWebView
        // when isHTTPS returns true; for http it only adds a label. So we verify by ensuring
        // the view hierarchy doesn't load http content - the safest check is that we have a
        // subview that is the label when URL is non-HTTPS. Actually the simplest test is:
        // create VC with http URL, load view, and verify (e.g. no webView or webView not loading).
        // PlayableAdViewController for http URL doesn't create a webView; it only adds a label.
        // So we could check that the VC's view has no WKWebView when given http. Let me check
        // the implementation - we only add webView when isHTTPS(url). So when url is http,
        // webView is never created (self.webView stays nil). So we can assert that after viewDidLoad
        // with http URL, the presented content is not a loaded webview. The cleanest test: instantiate
        // PlayableAdViewController with http URL, call loadViewIfNeeded and viewDidLoad, then assert
        // that the view has a subview that is the "Invalid URL" label or that webView is nil.
        // We don't expose webView. So we could add a simple check: for the VC with http URL,
        // find a label with text "Invalid URL (HTTPS only)" in the view hierarchy.
        let label = vc.view.subviews.compactMap { $0 as? UILabel }.first(where: { $0.text?.contains("HTTPS only") == true })
        XCTAssertNotNil(label, "Non-HTTPS URL should show invalid URL message and not load in WebView")
    }
}

// MARK: - Test delegates

private final class TestInStreamVideoAdDelegate: InStreamVideoAdDelegate {
    let onLoad: () -> Void
    let onFailure: (SDKAdError) -> Void
    var onStartPlayback: (() -> Void)?
    var onComplete: (() -> Void)?
    var onSkip: (() -> Void)?

    init(onLoad: @escaping () -> Void, onFailure: @escaping (SDKAdError) -> Void, onStartPlayback: (() -> Void)? = nil, onComplete: (() -> Void)? = nil, onSkip: (() -> Void)? = nil) {
        self.onLoad = onLoad
        self.onFailure = onFailure
        self.onStartPlayback = onStartPlayback
        self.onComplete = onComplete
        self.onSkip = onSkip
    }

    func inStreamVideoAdDidLoad(_ ad: InStreamVideoAd) { onLoad() }
    func inStreamVideoAd(_ ad: InStreamVideoAd, didFailWithError error: SDKAdError) { onFailure(error) }
    func inStreamVideoAdDidStartPlayback(_ ad: InStreamVideoAd) { onStartPlayback?() }
    func inStreamVideoAdDidComplete(_ ad: InStreamVideoAd) { onComplete?() }
    func inStreamVideoAdDidSkip(_ ad: InStreamVideoAd) { onSkip?() }
}

private final class TestPlayableAdDelegate: PlayableAdDelegate {
    let onLoad: (PlayableAd, URL) -> Void
    let onFailure: (SDKAdError) -> Void
    var onClose: (() -> Void)?

    init(onLoad: @escaping (PlayableAd, URL) -> Void, onFailure: @escaping (SDKAdError) -> Void, onClose: (() -> Void)? = nil) {
        self.onLoad = onLoad
        self.onFailure = onFailure
        self.onClose = onClose
    }

    func playableAdDidLoad(_ ad: PlayableAd, url: URL) { onLoad(ad, url) }
    func playableAd(_ ad: PlayableAd, didFailWithError error: SDKAdError) { onFailure(error) }
    func playableAdDidClose(_ ad: PlayableAd) { onClose?() }
}
