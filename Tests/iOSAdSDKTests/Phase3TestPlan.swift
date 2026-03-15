import XCTest
import UIKit
@testable import iOSAdSDK

// MARK: - Phase 3 Tests: Interstitial & App Open
//
// Interstitial: load success/failure (config, placement, consent), show after load (didShow, didDismiss),
// show before load (adNotReady). App Open: same load/show; frequency cap (show once, then within interval
// should not show / delegate frequencyCapped; after reset or short interval, can show again).

final class Phase3Tests: XCTestCase {

    override func setUp() {
        super.setUp()
        SDK.configure(
            appId: "test-app",
            placementIds: ["banner-1", "interstitial-1", "appopen-1"],
            attStatus: .authorized,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
    }

    override func tearDown() {
        AppOpenFrequencyStore.resetForTesting()
        super.tearDown()
    }

    // MARK: - Interstitial load

    func testInterstitialLoadSuccessInvokesDelegate() {
        let exp = expectation(description: "interstitial load success")
        let ad = InterstitialAd()
        let delegate = TestInterstitialDelegate(
            onLoad: { exp.fulfill() },
            onFailure: { _ in XCTFail("Expected success") }
        )
        ad.delegate = delegate
        ad.load(placementId: "interstitial-1")
        wait(for: [exp], timeout: 2.0)
    }

    func testInterstitialLoadFailureInvalidPlacement() {
        let exp = expectation(description: "interstitial load failure")
        let ad = InterstitialAd()
        let delegate = TestInterstitialDelegate(
            onLoad: { XCTFail("Expected failure") },
            onFailure: { error in
                if case .invalidPlacement = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: "nonexistent")
        wait(for: [exp], timeout: 1.0)
    }

    func testInterstitialLoadConfigMissing() {
        SDK.resetForTesting()
        let exp = expectation(description: "interstitial config missing")
        let ad = InterstitialAd()
        let delegate = TestInterstitialDelegate(
            onLoad: { XCTFail("Expected configMissing") },
            onFailure: { error in
                if case .configMissing = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: "interstitial-1")
        wait(for: [exp], timeout: 1.0)
    }

    func testInterstitialLoadConsentRequired() {
        SDK.configure(
            appId: "test-app",
            placementIds: ["interstitial-1"],
            attStatus: .denied,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
        let exp = expectation(description: "interstitial consent required")
        let ad = InterstitialAd()
        let delegate = TestInterstitialDelegate(
            onLoad: { XCTFail("Expected consentRequired") },
            onFailure: { error in
                if case .consentRequired = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: "interstitial-1")
        wait(for: [exp], timeout: 1.0)
    }

    // MARK: - Interstitial show

    func testInterstitialShowBeforeLoadInvokesAdNotReady() {
        let exp = expectation(description: "show before load adNotReady")
        let ad = InterstitialAd()
        let delegate = TestInterstitialDelegate(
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

    func testInterstitialShowAfterLoadDidShowAndDidDismiss() {
        let loadExp = expectation(description: "interstitial loaded")
        let showExp = expectation(description: "interstitial didShow")
        let dismissExp = expectation(description: "interstitial didDismiss")
        let ad = InterstitialAd()
        var presentedVC: FullScreenAdPresenterViewController?
        let delegate = TestInterstitialDelegate(
            onLoad: { loadExp.fulfill() },
            onFailure: { _ in XCTFail("Unexpected failure") },
            onShow: { showExp.fulfill() },
            onDismiss: { dismissExp.fulfill() }
        )
        ad.delegate = delegate
        ad.load(placementId: "interstitial-1")
        wait(for: [loadExp], timeout: 2.0)

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        ad.show(from: root)
        // Trigger appearance so viewDidAppear runs (unit tests don't get it automatically on iOS 13+)
        let _ = root.presentedViewController
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        presentedVC = root.presentedViewController as? FullScreenAdPresenterViewController
        presentedVC?.beginAppearanceTransition(true, animated: false)
        presentedVC?.endAppearanceTransition()
        wait(for: [showExp], timeout: 1.0)

        XCTAssertNotNil(presentedVC)
        presentedVC?.perform(Selector(("handleClose")))
        RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        wait(for: [dismissExp], timeout: 1.0)
    }

    func testInterstitialDidReceiveClick() {
        let loadExp = expectation(description: "interstitial loaded")
        let showExp = expectation(description: "interstitial didShow")
        let clickExp = expectation(description: "interstitial didReceiveClick")
        let ad = InterstitialAd()
        let delegate = TestInterstitialDelegate(
            onLoad: { loadExp.fulfill() },
            onFailure: { _ in XCTFail("Unexpected failure") },
            onShow: { showExp.fulfill() },
            onDismiss: nil,
            onClick: { clickExp.fulfill() }
        )
        ad.delegate = delegate
        ad.load(placementId: "interstitial-1")
        wait(for: [loadExp], timeout: 2.0)

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        ad.show(from: root)
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        let presentedVC = root.presentedViewController
        presentedVC?.beginAppearanceTransition(true, animated: false)
        presentedVC?.endAppearanceTransition()
        wait(for: [showExp], timeout: 1.0)

        XCTAssertNotNil(presentedVC)
        presentedVC?.perform(Selector(("handleAdTap")))
        wait(for: [clickExp], timeout: 0.5)
    }

    // MARK: - App Open load

    func testAppOpenLoadSuccessInvokesDelegate() {
        let exp = expectation(description: "app open load success")
        let ad = AppOpenAd()
        let delegate = TestAppOpenDelegate(
            onLoad: { exp.fulfill() },
            onFailure: { _ in XCTFail("Expected success") }
        )
        ad.delegate = delegate
        ad.load(placementId: "appopen-1")
        wait(for: [exp], timeout: 2.0)
    }

    func testAppOpenLoadFailureInvalidPlacement() {
        let exp = expectation(description: "app open load failure")
        let ad = AppOpenAd()
        let delegate = TestAppOpenDelegate(
            onLoad: { XCTFail("Expected failure") },
            onFailure: { error in
                if case .invalidPlacement = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: "nonexistent")
        wait(for: [exp], timeout: 1.0)
    }

    func testAppOpenLoadConfigMissing() {
        SDK.resetForTesting()
        let exp = expectation(description: "app open config missing")
        let ad = AppOpenAd()
        let delegate = TestAppOpenDelegate(
            onLoad: { XCTFail("Expected configMissing") },
            onFailure: { error in
                if case .configMissing = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: "appopen-1")
        wait(for: [exp], timeout: 1.0)
    }

    func testAppOpenLoadConsentRequired() {
        SDK.configure(
            appId: "test-app",
            placementIds: ["appopen-1"],
            attStatus: .denied,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
        let exp = expectation(description: "app open consent required")
        let ad = AppOpenAd()
        let delegate = TestAppOpenDelegate(
            onLoad: { XCTFail("Expected consentRequired") },
            onFailure: { error in
                if case .consentRequired = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: "appopen-1")
        wait(for: [exp], timeout: 1.0)
    }

    // MARK: - App Open show

    func testAppOpenShowBeforeLoadInvokesAdNotReady() {
        let exp = expectation(description: "app open show before load")
        let ad = AppOpenAd()
        let delegate = TestAppOpenDelegate(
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

    func testAppOpenCheckAndShowIfNeededWhenNotLoadedDoesNothing() {
        let ad = AppOpenAd()
        let exp = expectation(description: "no delegate call when not loaded")
        exp.isInverted = true
        let delegate = TestAppOpenDelegate(
            onLoad: { exp.fulfill() },
            onFailure: { _ in exp.fulfill() }
        )
        ad.delegate = delegate
        let vc = UIViewController()
        ad.checkAndShowIfNeeded(from: vc)
        wait(for: [exp], timeout: 0.3)
    }

    func testAppOpenShowAfterLoadDidShowAndDidDismiss() {
        let loadExp = expectation(description: "app open loaded")
        let showExp = expectation(description: "app open didShow")
        let dismissExp = expectation(description: "app open didDismiss")
        let ad = AppOpenAd()
        let delegate = TestAppOpenDelegate(
            onLoad: { loadExp.fulfill() },
            onFailure: { _ in XCTFail("Unexpected failure") },
            onShow: { showExp.fulfill() },
            onDismiss: { dismissExp.fulfill() }
        )
        ad.delegate = delegate
        ad.load(placementId: "appopen-1")
        wait(for: [loadExp], timeout: 2.0)

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        ad.show(from: root)
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        let presentedVC = root.presentedViewController as? FullScreenAdPresenterViewController
        presentedVC?.beginAppearanceTransition(true, animated: false)
        presentedVC?.endAppearanceTransition()
        wait(for: [showExp], timeout: 1.0)

        XCTAssertNotNil(presentedVC)
        presentedVC?.perform(Selector(("handleClose")))
        RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        wait(for: [dismissExp], timeout: 1.0)
    }

    func testAppOpenDidReceiveClick() {
        let loadExp = expectation(description: "app open loaded")
        let showExp = expectation(description: "app open didShow")
        let clickExp = expectation(description: "app open didReceiveClick")
        let ad = AppOpenAd()
        let delegate = TestAppOpenDelegate(
            onLoad: { loadExp.fulfill() },
            onFailure: { _ in XCTFail("Unexpected failure") },
            onShow: { showExp.fulfill() },
            onDismiss: nil,
            onClick: { clickExp.fulfill() }
        )
        ad.delegate = delegate
        ad.load(placementId: "appopen-1")
        wait(for: [loadExp], timeout: 2.0)

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        ad.show(from: root)
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        let presentedVC = root.presentedViewController
        presentedVC?.beginAppearanceTransition(true, animated: false)
        presentedVC?.endAppearanceTransition()
        wait(for: [showExp], timeout: 1.0)

        XCTAssertNotNil(presentedVC)
        presentedVC?.perform(Selector(("handleAdTap")))
        wait(for: [clickExp], timeout: 0.5)
    }

    // MARK: - App Open frequency cap

    func testAppOpenFrequencyCapWithinIntervalDoesNotShow() {
        let loadExp = expectation(description: "app open loaded")
        let ad = AppOpenAd.shared
        let delegate = TestAppOpenDelegate(
            onLoad: { loadExp.fulfill() },
            onFailure: { _ in }
        )
        ad.delegate = delegate
        AppOpenAd.minIntervalBetweenShows = 3600
        ad.load(placementId: "appopen-1")
        wait(for: [loadExp], timeout: 2.0)

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        ad.show(from: root)
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        let presentedVC = root.presentedViewController as? FullScreenAdPresenterViewController
        presentedVC?.beginAppearanceTransition(true, animated: false)
        presentedVC?.endAppearanceTransition()
        let dismissExp = expectation(description: "first show dismissed")
        delegate.onDismiss = { dismissExp.fulfill() }
        presentedVC?.perform(Selector(("handleClose")))
        RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        wait(for: [dismissExp], timeout: 1.0)

        ad.load(placementId: "appopen-1")
        let loadExp2 = expectation(description: "second load")
        delegate.onLoad = { loadExp2.fulfill() }
        wait(for: [loadExp2], timeout: 2.0)

        let freqCapExp = expectation(description: "frequency capped")
        delegate.onFailure = { error in
            if case .frequencyCapped = error { freqCapExp.fulfill() }
        }
        ad.checkAndShowIfNeeded(from: root)
        wait(for: [freqCapExp], timeout: 0.5)
    }

    func testAppOpenFrequencyCapAfterResetCanShowAgain() {
        let loadExp = expectation(description: "app open loaded")
        let ad = AppOpenAd()
        let delegate = TestAppOpenDelegate(
            onLoad: { loadExp.fulfill() },
            onFailure: { _ in }
        )
        ad.delegate = delegate
        AppOpenAd.minIntervalBetweenShows = 3600
        ad.load(placementId: "appopen-1")
        wait(for: [loadExp], timeout: 2.0)

        let root = UIViewController()
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        window.rootViewController = root
        window.makeKeyAndVisible()
        ad.show(from: root)
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        let presentedVC = root.presentedViewController as? FullScreenAdPresenterViewController
        presentedVC?.beginAppearanceTransition(true, animated: false)
        presentedVC?.endAppearanceTransition()
        let dismissExp = expectation(description: "first dismiss")
        delegate.onDismiss = { dismissExp.fulfill() }
        presentedVC?.perform(Selector(("handleClose")))
        RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        wait(for: [dismissExp], timeout: 1.0)

        AppOpenFrequencyStore.resetForTesting()
        ad.load(placementId: "appopen-1")
        let loadExp2 = expectation(description: "load again")
        delegate.onLoad = { loadExp2.fulfill() }
        wait(for: [loadExp2], timeout: 2.0)

        // Use a fresh window/root for the second show so presentation hierarchy is valid
        let root2 = UIViewController()
        let window2 = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        window2.rootViewController = root2
        window2.makeKeyAndVisible()
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))

        let showExp = expectation(description: "show after reset")
        delegate.onShow = { showExp.fulfill() }
        ad.checkAndShowIfNeeded(from: root2)
        RunLoop.current.run(until: Date().addingTimeInterval(0.3))
        if let vc = root2.presentedViewController as? FullScreenAdPresenterViewController {
            vc.beginAppearanceTransition(true, animated: false)
            vc.endAppearanceTransition()
        }
        wait(for: [showExp], timeout: 1.0)
    }
}

private final class TestInterstitialDelegate: InterstitialAdDelegate {
    var onLoad: () -> Void
    var onFailure: (SDKAdError) -> Void
    var onShow: (() -> Void)?
    var onDismiss: (() -> Void)?
    var onClick: (() -> Void)?

    init(onLoad: @escaping () -> Void, onFailure: @escaping (SDKAdError) -> Void, onShow: (() -> Void)? = nil, onDismiss: (() -> Void)? = nil, onClick: (() -> Void)? = nil) {
        self.onLoad = onLoad
        self.onFailure = onFailure
        self.onShow = onShow
        self.onDismiss = onDismiss
        self.onClick = onClick
    }

    func interstitialAdDidLoad(_ ad: InterstitialAdProtocol) { onLoad() }
    func interstitialAd(_ ad: InterstitialAdProtocol, didFailWithError error: SDKAdError) { onFailure(error) }
    func interstitialAdDidShow(_ ad: InterstitialAdProtocol) { onShow?() }
    func interstitialAdDidDismiss(_ ad: InterstitialAdProtocol) { onDismiss?() }
    func interstitialAdDidReceiveClick(_ ad: InterstitialAdProtocol) { onClick?() }
}

private final class TestAppOpenDelegate: AppOpenAdDelegate {
    var onLoad: () -> Void
    var onFailure: (SDKAdError) -> Void
    var onShow: (() -> Void)?
    var onDismiss: (() -> Void)?
    var onClick: (() -> Void)?

    init(onLoad: @escaping () -> Void, onFailure: @escaping (SDKAdError) -> Void, onShow: (() -> Void)? = nil, onDismiss: (() -> Void)? = nil, onClick: (() -> Void)? = nil) {
        self.onLoad = onLoad
        self.onFailure = onFailure
        self.onShow = onShow
        self.onDismiss = onDismiss
        self.onClick = onClick
    }

    func appOpenAdDidLoad(_ ad: AppOpenAd) { onLoad() }
    func appOpenAd(_ ad: AppOpenAd, didFailWithError error: SDKAdError) { onFailure(error) }
    func appOpenAdDidShow(_ ad: AppOpenAd) { onShow?() }
    func appOpenAdDidDismiss(_ ad: AppOpenAd) { onDismiss?() }
    func appOpenAdDidReceiveClick(_ ad: AppOpenAd) { onClick?() }
}
