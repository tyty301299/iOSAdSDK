import XCTest
import UIKit
@testable import iOSAdSDK

// MARK: - Phase 4 Tests: Rewarded & Rewarded Interstitial
//
// Rewarded: load success/failure (config, placement, consent), show before load (adNotReady),
// show after load → user taps Complete → didRewardUser called with reward then didDismiss.
// Rewarded Interstitial: same load/show; user taps Skip → didDismiss without didRewardUser;
// user taps Complete → didRewardUser then didDismiss.

final class Phase4Tests: XCTestCase {

    private let rewardedPlacementId = "rewarded-1"
    private let rewardedInterstitialPlacementId = "rewarded-interstitial-1"

    override func setUp() {
        super.setUp()
        SDK.configure(
            appId: "test-app",
            placementIds: ["banner-1", "interstitial-1", "appopen-1", "rewarded-1", "rewarded-interstitial-1"],
            attStatus: .authorized,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
    }

    // MARK: - Rewarded load

    func testRewardedLoadSuccessInvokesDelegate() {
        let exp = expectation(description: "rewarded load success")
        let ad = RewardedAd()
        let delegate = TestRewardedDelegate(
            onLoad: { exp.fulfill() },
            onFailure: { _ in XCTFail("Expected success") }
        )
        ad.delegate = delegate
        ad.load(placementId: rewardedPlacementId)
        wait(for: [exp], timeout: 2.0)
    }

    func testRewardedLoadFailureInvalidPlacement() {
        let exp = expectation(description: "rewarded load failure")
        let ad = RewardedAd()
        let delegate = TestRewardedDelegate(
            onLoad: { XCTFail("Expected failure") },
            onFailure: { error in
                if case .invalidPlacement = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: "nonexistent")
        wait(for: [exp], timeout: 1.0)
    }

    func testRewardedLoadConfigMissing() {
        SDK.resetForTesting()
        let exp = expectation(description: "rewarded config missing")
        let ad = RewardedAd()
        let delegate = TestRewardedDelegate(
            onLoad: { XCTFail("Expected configMissing") },
            onFailure: { error in
                if case .configMissing = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: rewardedPlacementId)
        wait(for: [exp], timeout: 1.0)
    }

    func testRewardedLoadConsentRequired() {
        SDK.configure(
            appId: "test-app",
            placementIds: [rewardedPlacementId],
            attStatus: .denied,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
        let exp = expectation(description: "rewarded consent required")
        let ad = RewardedAd()
        let delegate = TestRewardedDelegate(
            onLoad: { XCTFail("Expected consentRequired") },
            onFailure: { error in
                if case .consentRequired = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: rewardedPlacementId)
        wait(for: [exp], timeout: 1.0)
    }

    // MARK: - Rewarded show

    func testRewardedShowBeforeLoadInvokesAdNotReady() {
        let exp = expectation(description: "rewarded show before load adNotReady")
        let ad = RewardedAd()
        let delegate = TestRewardedDelegate(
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

    func testRewardedShowAfterLoadUserTapsCompleteDidRewardUserThenDidDismiss() {
        let loadExp = expectation(description: "rewarded loaded")
        let showExp = expectation(description: "rewarded didShow")
        let rewardExp = expectation(description: "rewarded didRewardUser")
        let dismissExp = expectation(description: "rewarded didDismiss")
        let ad = RewardedAd()
        var receivedReward: Reward?
        let delegate = TestRewardedDelegate(
            onLoad: { loadExp.fulfill() },
            onFailure: { _ in XCTFail("Unexpected failure") },
            onShow: { showExp.fulfill() },
            onDismiss: { dismissExp.fulfill() },
            onReward: { reward in
                receivedReward = reward
                rewardExp.fulfill()
            }
        )
        ad.delegate = delegate
        ad.load(placementId: rewardedPlacementId)
        wait(for: [loadExp], timeout: 2.0)

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        ad.show(from: root)
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        let presentedVC = root.presentedViewController as? RewardedAdPresenterViewController
        presentedVC?.beginAppearanceTransition(true, animated: false)
        presentedVC?.endAppearanceTransition()
        wait(for: [showExp], timeout: 1.0)

        XCTAssertNotNil(presentedVC)
        presentedVC?.perform(Selector(("handleComplete")))
        wait(for: [rewardExp], timeout: 0.5)
        XCTAssertEqual(receivedReward?.amount, 10)
        XCTAssertEqual(receivedReward?.type, "coin")
        wait(for: [dismissExp], timeout: 1.0)
    }

    // MARK: - Rewarded Interstitial load

    func testRewardedInterstitialLoadSuccessInvokesDelegate() {
        let exp = expectation(description: "rewarded interstitial load success")
        let ad = RewardedInterstitialAd()
        let delegate = TestRewardedInterstitialDelegate(
            onLoad: { exp.fulfill() },
            onFailure: { _ in XCTFail("Expected success") }
        )
        ad.delegate = delegate
        ad.load(placementId: rewardedInterstitialPlacementId)
        wait(for: [exp], timeout: 2.0)
    }

    func testRewardedInterstitialLoadFailureInvalidPlacement() {
        let exp = expectation(description: "rewarded interstitial load failure")
        let ad = RewardedInterstitialAd()
        let delegate = TestRewardedInterstitialDelegate(
            onLoad: { XCTFail("Expected failure") },
            onFailure: { error in
                if case .invalidPlacement = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: "nonexistent")
        wait(for: [exp], timeout: 1.0)
    }

    func testRewardedInterstitialLoadConfigMissing() {
        SDK.resetForTesting()
        let exp = expectation(description: "rewarded interstitial config missing")
        let ad = RewardedInterstitialAd()
        let delegate = TestRewardedInterstitialDelegate(
            onLoad: { XCTFail("Expected configMissing") },
            onFailure: { error in
                if case .configMissing = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: rewardedInterstitialPlacementId)
        wait(for: [exp], timeout: 1.0)
    }

    func testRewardedInterstitialLoadConsentRequired() {
        SDK.configure(
            appId: "test-app",
            placementIds: [rewardedInterstitialPlacementId],
            attStatus: .denied,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
        let exp = expectation(description: "rewarded interstitial consent required")
        let ad = RewardedInterstitialAd()
        let delegate = TestRewardedInterstitialDelegate(
            onLoad: { XCTFail("Expected consentRequired") },
            onFailure: { error in
                if case .consentRequired = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: rewardedInterstitialPlacementId)
        wait(for: [exp], timeout: 1.0)
    }

    // MARK: - Rewarded Interstitial show

    func testRewardedInterstitialShowBeforeLoadInvokesAdNotReady() {
        let exp = expectation(description: "rewarded interstitial show before load")
        let ad = RewardedInterstitialAd()
        let delegate = TestRewardedInterstitialDelegate(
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

    func testRewardedInterstitialUserTapsSkipDidDismissWithoutDidRewardUser() {
        let loadExp = expectation(description: "rewarded interstitial loaded")
        let showExp = expectation(description: "rewarded interstitial didShow")
        let dismissExp = expectation(description: "rewarded interstitial didDismiss")
        let ad = RewardedInterstitialAd()
        var rewardCallCount = 0
        let delegate = TestRewardedInterstitialDelegate(
            onLoad: { loadExp.fulfill() },
            onFailure: { _ in XCTFail("Unexpected failure") },
            onShow: { showExp.fulfill() },
            onDismiss: { dismissExp.fulfill() },
            onReward: { _ in rewardCallCount += 1 }
        )
        ad.delegate = delegate
        ad.load(placementId: rewardedInterstitialPlacementId)
        wait(for: [loadExp], timeout: 2.0)

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        ad.show(from: root)
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        let presentedVC = root.presentedViewController as? RewardedAdPresenterViewController
        presentedVC?.beginAppearanceTransition(true, animated: false)
        presentedVC?.endAppearanceTransition()
        wait(for: [showExp], timeout: 1.0)

        XCTAssertNotNil(presentedVC)
        presentedVC?.perform(Selector(("handleSkip")))
        wait(for: [dismissExp], timeout: 1.0)
        XCTAssertEqual(rewardCallCount, 0, "didRewardUser must not be called when user skips")
    }

    func testRewardedInterstitialUserTapsCompleteDidRewardUserThenDidDismiss() {
        let loadExp = expectation(description: "rewarded interstitial loaded")
        let showExp = expectation(description: "rewarded interstitial didShow")
        let rewardExp = expectation(description: "rewarded interstitial didRewardUser")
        let dismissExp = expectation(description: "rewarded interstitial didDismiss")
        let ad = RewardedInterstitialAd()
        var receivedReward: Reward?
        let delegate = TestRewardedInterstitialDelegate(
            onLoad: { loadExp.fulfill() },
            onFailure: { _ in XCTFail("Unexpected failure") },
            onShow: { showExp.fulfill() },
            onDismiss: { dismissExp.fulfill() },
            onReward: { reward in
                receivedReward = reward
                rewardExp.fulfill()
            }
        )
        ad.delegate = delegate
        ad.load(placementId: rewardedInterstitialPlacementId)
        wait(for: [loadExp], timeout: 2.0)

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        ad.show(from: root)
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        let presentedVC = root.presentedViewController as? RewardedAdPresenterViewController
        presentedVC?.beginAppearanceTransition(true, animated: false)
        presentedVC?.endAppearanceTransition()
        wait(for: [showExp], timeout: 1.0)

        XCTAssertNotNil(presentedVC)
        presentedVC?.perform(Selector(("handleComplete")))
        wait(for: [rewardExp], timeout: 0.5)
        XCTAssertEqual(receivedReward?.amount, 10)
        XCTAssertEqual(receivedReward?.type, "coin")
        wait(for: [dismissExp], timeout: 1.0)
    }
}

// MARK: - Test delegates

private final class TestRewardedDelegate: RewardedAdDelegate {
    var onLoad: () -> Void
    var onFailure: (SDKAdError) -> Void
    var onShow: (() -> Void)?
    var onDismiss: (() -> Void)?
    var onReward: ((Reward) -> Void)?

    init(onLoad: @escaping () -> Void, onFailure: @escaping (SDKAdError) -> Void, onShow: (() -> Void)? = nil, onDismiss: (() -> Void)? = nil, onReward: ((Reward) -> Void)? = nil) {
        self.onLoad = onLoad
        self.onFailure = onFailure
        self.onShow = onShow
        self.onDismiss = onDismiss
        self.onReward = onReward
    }

    func rewardedAdDidLoad(_ ad: RewardedAd) { onLoad() }
    func rewardedAd(_ ad: RewardedAd, didFailWithError error: SDKAdError) { onFailure(error) }
    func rewardedAdDidShow(_ ad: RewardedAd) { onShow?() }
    func rewardedAdDidDismiss(_ ad: RewardedAd) { onDismiss?() }
    func rewardedAd(_ ad: RewardedAd, didRewardUser reward: Reward) { onReward?(reward) }
}

private final class TestRewardedInterstitialDelegate: RewardedInterstitialAdDelegate {
    var onLoad: () -> Void
    var onFailure: (SDKAdError) -> Void
    var onShow: (() -> Void)?
    var onDismiss: (() -> Void)?
    var onReward: ((Reward) -> Void)?

    init(onLoad: @escaping () -> Void, onFailure: @escaping (SDKAdError) -> Void, onShow: (() -> Void)? = nil, onDismiss: (() -> Void)? = nil, onReward: ((Reward) -> Void)? = nil) {
        self.onLoad = onLoad
        self.onFailure = onFailure
        self.onShow = onShow
        self.onDismiss = onDismiss
        self.onReward = onReward
    }

    func rewardedInterstitialAdDidLoad(_ ad: RewardedInterstitialAd) { onLoad() }
    func rewardedInterstitialAd(_ ad: RewardedInterstitialAd, didFailWithError error: SDKAdError) { onFailure(error) }
    func rewardedInterstitialAdDidShow(_ ad: RewardedInterstitialAd) { onShow?() }
    func rewardedInterstitialAdDidDismiss(_ ad: RewardedInterstitialAd) { onDismiss?() }
    func rewardedInterstitialAd(_ ad: RewardedInterstitialAd, didRewardUser reward: Reward) { onReward?(reward) }
}
