import XCTest
import UIKit
@testable import iOSAdSDK

final class BannerTests: XCTestCase {

    override func setUp() {
        super.setUp()
        SDK.configure(
            appId: "test-app",
            placementIds: ["banner-1"],
            attStatus: .authorized,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
    }

    func testBannerLoadSuccessInvokesDelegate() {
        let exp = expectation(description: "load success")
        let banner = BannerAdView(frame: CGRect(x: 0, y: 0, width: 320, height: 50))
        let delegate = TestBannerDelegate(onLoad: { exp.fulfill() }, onFailure: { _ in XCTFail("Expected success") })
        banner.delegate = delegate
        banner.load(placementId: "banner-1")
        wait(for: [exp], timeout: 2.0)
    }

    func testBannerLoadWithoutConfigInvokesFailure() {
        // Use a placement that would require config; we already configured above, so instead
        // test invalid placement to get failure path.
        let exp = expectation(description: "load failure")
        let banner = BannerAdView(frame: .zero)
        let delegate = TestBannerDelegate(onLoad: { XCTFail("Expected failure") }, onFailure: { _ in exp.fulfill() })
        banner.delegate = delegate
        banner.load(placementId: "nonexistent-placement")
        wait(for: [exp], timeout: 1.0)
    }

    func testBannerLoadConsentRequiredWhenAttDenied() {
        SDK.configure(
            appId: "test-app",
            placementIds: ["banner-1"],
            attStatus: .denied,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
        let exp = expectation(description: "consent required")
        let banner = BannerAdView(frame: .zero)
        let delegate = TestBannerDelegate(onLoad: { XCTFail("Expected consentRequired") }, onFailure: { error in
            if case .consentRequired = error { exp.fulfill() }
        })
        banner.delegate = delegate
        banner.load(placementId: "banner-1")
        wait(for: [exp], timeout: 1.0)
    }

    func testBannerLoadConfigMissingInvokesFailure() {
        SDK.resetForTesting()
        let exp = expectation(description: "config missing")
        let banner = BannerAdView(frame: .zero)
        let delegate = TestBannerDelegate(onLoad: { XCTFail("Expected configMissing") }, onFailure: { error in
            if case .configMissing = error { exp.fulfill() }
        })
        banner.delegate = delegate
        banner.load(placementId: "banner-1")
        wait(for: [exp], timeout: 1.0)
    }

    func testBannerClickInvokesDelegateWhenLoaded() {
        let loadExp = expectation(description: "load success")
        let clickExp = expectation(description: "click")
        let banner = BannerAdView(frame: CGRect(x: 0, y: 0, width: 320, height: 50))
        let delegate = TestBannerDelegate(
            onLoad: { loadExp.fulfill() },
            onFailure: { _ in XCTFail("Expected load success") },
            onClick: { clickExp.fulfill() }
        )
        banner.delegate = delegate
        banner.load(placementId: "banner-1")
        wait(for: [loadExp], timeout: 2.0)
        // Simulate tap by invoking the view's handleTap (BannerAdView uses @objc private handleTap)
        banner.perform(Selector(("handleTap")))
        wait(for: [clickExp], timeout: 0.5)
    }

    func testBannerClickDoesNotInvokeDelegateWhenNotLoaded() {
        var clickCount = 0
        let banner = BannerAdView(frame: .zero)
        let delegate = TestBannerDelegate(onLoad: {}, onFailure: { _ in }, onClick: { clickCount += 1 })
        banner.delegate = delegate
        // Simulate tap when no ad loaded; handleTap guards on loadedPayload != nil so delegate should not be called
        banner.perform(Selector(("handleTap")))
        XCTAssertEqual(clickCount, 0)
    }

    func testBannerLoadWhenAlreadyLoadingDoesNotDoubleInvokeCallback() {
        // Configure with a placement; load twice in quick succession. Mock has 0.3s delay so second load
        // is ignored (guard !isLoading). We should get exactly one success.
        let exp = expectation(description: "single load success")
        exp.expectedFulfillmentCount = 1
        var loadCount = 0
        let banner = BannerAdView(frame: .zero)
        let delegate = TestBannerDelegate(
            onLoad: {
                loadCount += 1
                exp.fulfill()
            },
            onFailure: { _ in XCTFail("Expected single success") }
        )
        banner.delegate = delegate
        banner.load(placementId: "banner-1")
        banner.load(placementId: "banner-1")
        wait(for: [exp], timeout: 2.0)
        XCTAssertEqual(loadCount, 1)
    }

    func testMultiplePlacementsLoadSuccess() {
        SDK.configure(
            appId: "test-app",
            placementIds: ["banner-1", "banner-2"],
            attStatus: .authorized,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
        let banner = BannerAdView(frame: .zero)
        let exp1 = expectation(description: "load banner-1")
        let delegate1 = TestBannerDelegate(onLoad: { exp1.fulfill() }, onFailure: { _ in XCTFail("First load should succeed") })
        banner.delegate = delegate1
        banner.load(placementId: "banner-1")
        wait(for: [exp1], timeout: 2.0)

        let exp2 = expectation(description: "load banner-2")
        let delegate2 = TestBannerDelegate(onLoad: { exp2.fulfill() }, onFailure: { _ in XCTFail("Second load should succeed") })
        banner.delegate = delegate2
        banner.load(placementId: "banner-2")
        wait(for: [exp2], timeout: 2.0)
    }
}

private final class TestBannerDelegate: BannerAdDelegate {
    let onLoad: () -> Void
    let onFailure: (SDKAdError) -> Void
    var onClick: (() -> Void)?
    init(onLoad: @escaping () -> Void, onFailure: @escaping (SDKAdError) -> Void, onClick: (() -> Void)? = nil) {
        self.onLoad = onLoad
        self.onFailure = onFailure
        self.onClick = onClick
    }
    func bannerAdDidLoad(_ banner: BannerAdView) { onLoad() }
    func bannerAd(_ banner: BannerAdView, didFailWithError error: SDKAdError) { onFailure(error) }
    func bannerAdDidReceiveClick(_ banner: BannerAdView) { onClick?() }
}
