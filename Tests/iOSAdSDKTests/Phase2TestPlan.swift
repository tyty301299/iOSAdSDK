import XCTest
import UIKit
@testable import iOSAdSDK

// MARK: - Phase 2 Test Plan (MREC, Adaptive Banner, Sticky Banner)
//
// Phase 2 tests for MREC, Adaptive banner, and Sticky banner. Uses the same patterns as BannerTests:
// configure SDK, use mock loader where applicable, assert delegate callbacks and error paths.
//
// --- MREC (300×250) ---
// • testMRECLoadSuccessInvokesDelegate – configure SDK, load MREC placement, expect bannerAdDidLoad (or MREC-specific delegate).
// • testMRECLoadFailureInvokesDelegate – invalid placement or consent denied, expect didFailWithError with correct SDKAdError.
// • testMRECDimensions – assert MREC ad view or payload size is 300×250.
// • testMRECLoadConfigMissing – SDK not configured, expect configMissing.
// • testMRECLoadConsentRequired – ATT denied, expect consentRequired.
// • If MREC shares the same loader/pipeline as Banner: test that pipeline with MREC placement/size params.
//
// --- Adaptive Banner (width-based height) ---
// • testAdaptiveBannerHeightForWidth – given container width (e.g. 320, 375, 414), assert computed height matches design (e.g. 50, 90, or formula).
// • testAdaptiveBannerLoadSuccess – load adaptive banner, expect load callback and correct size applied.
// • testAdaptiveBannerLoadFailure – invalid placement or consent, expect failure callback.
// • testAdaptiveBannerEdgeCases – zero width, very large width, nil container width if applicable.
//
// --- Sticky Banner (fixed top/bottom) ---
// • testStickyBannerLoadSuccess – load sticky banner, expect load callback (positioning is layout/UI).
// • testStickyBannerLoadFailure – same error paths as banner (configMissing, invalidPlacement, consentRequired).
// • testStickyBannerPositionTop – if position is testable (e.g. enum or constraint), assert top position set.
// • testStickyBannerPositionBottom – assert bottom position set.
// • Sticky positioning that depends on window/safe area may require UI tests or snapshot tests when implemented.
//
// --- Shared pipeline (if MREC/Adaptive/Sticky use same loader as Banner) ---
// • testSharedPipelineWithDifferentSizes – load banner then MREC (or different sizes), verify both succeed and sizes differ.
// • testSharedPipelineErrorPropagation – loader returns noFill/timeout (if injectable), verify delegate receives correct error.
//
// --- Timeout (Phase 1 note) ---
// • Timeout is not currently testable in the banner flow without an injectable loader; MockBannerLoader always succeeds.
//   TODO: When adding loader DI or a test double, add: testBannerLoadTimeoutInvokesFailureWithTimeoutError.

final class Phase2Tests: XCTestCase {

    override func setUp() {
        super.setUp()
        SDK.configure(
            appId: "test-app",
            placementIds: ["banner-1", "mrec-1"],
            attStatus: .authorized,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
    }

    // MARK: - MREC

    func testMRECLoadSuccessInvokesDelegate() {
        let exp = expectation(description: "MREC load success")
        let mrec = MRECAdView(frame: CGRect(x: 0, y: 0, width: 300, height: 250))
        let delegate = TestDisplayAdDelegate(onLoad: { exp.fulfill() }, onFailure: { _ in XCTFail("Expected success") })
        mrec.delegate = delegate
        mrec.load(placementId: "mrec-1")
        wait(for: [exp], timeout: 2.0)
    }

    func testMRECLoadFailureInvokesDelegate() {
        let exp = expectation(description: "MREC load failure")
        let mrec = MRECAdView(frame: .zero)
        let delegate = TestDisplayAdDelegate(onLoad: { XCTFail("Expected failure") }, onFailure: { error in
            if case .invalidPlacement = error { exp.fulfill() }
        })
        mrec.delegate = delegate
        mrec.load(placementId: "nonexistent-placement")
        wait(for: [exp], timeout: 1.0)
    }

    func testMRECDimensions() {
        XCTAssertEqual(SDKConstants.mrecWidth, 300)
        XCTAssertEqual(SDKConstants.mrecHeight, 250)
        XCTAssertEqual(MockAdPayload.defaultMREC.width, 300)
        XCTAssertEqual(MockAdPayload.defaultMREC.height, 250)
    }

    func testMRECLoadConfigMissing() {
        SDK.resetForTesting()
        let exp = expectation(description: "config missing")
        let mrec = MRECAdView(frame: .zero)
        let delegate = TestDisplayAdDelegate(onLoad: { XCTFail("Expected configMissing") }, onFailure: { error in
            if case .configMissing = error { exp.fulfill() }
        })
        mrec.delegate = delegate
        mrec.load(placementId: "mrec-1")
        wait(for: [exp], timeout: 1.0)
    }

    func testMRECLoadConsentRequired() {
        SDK.configure(
            appId: "test-app",
            placementIds: ["mrec-1"],
            attStatus: .denied,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
        let exp = expectation(description: "consent required")
        let mrec = MRECAdView(frame: .zero)
        let delegate = TestDisplayAdDelegate(onLoad: { XCTFail("Expected consentRequired") }, onFailure: { error in
            if case .consentRequired = error { exp.fulfill() }
        })
        mrec.delegate = delegate
        mrec.load(placementId: "mrec-1")
        wait(for: [exp], timeout: 1.0)
    }

    // MARK: - Adaptive Banner

    func testAdaptiveBannerHeightForWidth() {
        XCTAssertEqual(AdaptiveBannerAdView.height(forContainerWidth: 320), 50)
        XCTAssertEqual(AdaptiveBannerAdView.height(forContainerWidth: 375), 50)
        XCTAssertEqual(AdaptiveBannerAdView.height(forContainerWidth: 400), 90)
        XCTAssertEqual(AdaptiveBannerAdView.height(forContainerWidth: 414), 90)
    }

    func testAdaptiveBannerLoadSuccess() {
        let exp = expectation(description: "adaptive load success")
        let adaptive = AdaptiveBannerAdView(frame: CGRect(x: 0, y: 0, width: 320, height: 50))
        let delegate = TestDisplayAdDelegate(onLoad: { exp.fulfill() }, onFailure: { _ in XCTFail("Expected success") })
        adaptive.delegate = delegate
        adaptive.load(placementId: "banner-1")
        wait(for: [exp], timeout: 2.0)
    }

    func testAdaptiveBannerLoadFailure() {
        let exp = expectation(description: "adaptive load failure")
        let adaptive = AdaptiveBannerAdView(frame: .zero)
        let delegate = TestDisplayAdDelegate(onLoad: { XCTFail("Expected failure") }, onFailure: { error in
            if case .invalidPlacement = error { exp.fulfill() }
        })
        adaptive.delegate = delegate
        adaptive.load(placementId: "invalid-placement")
        wait(for: [exp], timeout: 1.0)
    }

    func testAdaptiveBannerLoadConfigMissing() {
        SDK.resetForTesting()
        let exp = expectation(description: "adaptive config missing")
        let adaptive = AdaptiveBannerAdView(frame: .zero)
        let delegate = TestDisplayAdDelegate(onLoad: { XCTFail("Expected configMissing") }, onFailure: { error in
            if case .configMissing = error { exp.fulfill() }
        })
        adaptive.delegate = delegate
        adaptive.load(placementId: "banner-1")
        wait(for: [exp], timeout: 1.0)
    }

    func testAdaptiveBannerLoadConsentRequired() {
        SDK.configure(
            appId: "test-app",
            placementIds: ["banner-1"],
            attStatus: .denied,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
        let exp = expectation(description: "adaptive consent required")
        let adaptive = AdaptiveBannerAdView(frame: .zero)
        let delegate = TestDisplayAdDelegate(onLoad: { XCTFail("Expected consentRequired") }, onFailure: { error in
            if case .consentRequired = error { exp.fulfill() }
        })
        adaptive.delegate = delegate
        adaptive.load(placementId: "banner-1")
        wait(for: [exp], timeout: 1.0)
    }

    func testAdaptiveBannerEdgeCases() {
        // Zero width clamped to 1 -> height 50 (1 < 400)
        XCTAssertEqual(AdaptiveBannerAdView.height(forContainerWidth: 0), 50)
        // Very large width -> 90
        XCTAssertEqual(AdaptiveBannerAdView.height(forContainerWidth: 10_000), 90)
        XCTAssertEqual(AdaptiveBannerAdView.height(forContainerWidth: 399), 50)
        XCTAssertEqual(AdaptiveBannerAdView.height(forContainerWidth: 400), 90)
    }

    // MARK: - Sticky Banner

    func testStickyBannerLoadSuccess() {
        let exp = expectation(description: "sticky load success")
        let sticky = StickyBannerAdView(frame: CGRect(x: 0, y: 0, width: 320, height: 50))
        let delegate = TestDisplayAdDelegate(onLoad: { exp.fulfill() }, onFailure: { _ in XCTFail("Expected success") })
        sticky.delegate = delegate
        sticky.load(placementId: "banner-1")
        wait(for: [exp], timeout: 2.0)
    }

    func testStickyBannerLoadFailure() {
        let exp = expectation(description: "sticky load failure")
        let sticky = StickyBannerAdView(frame: .zero)
        let delegate = TestDisplayAdDelegate(onLoad: { XCTFail("Expected failure") }, onFailure: { error in
            if case .invalidPlacement = error { exp.fulfill() }
        })
        sticky.delegate = delegate
        sticky.load(placementId: "nonexistent")
        wait(for: [exp], timeout: 1.0)
    }

    func testStickyBannerLoadConfigMissing() {
        SDK.resetForTesting()
        let exp = expectation(description: "sticky config missing")
        let sticky = StickyBannerAdView(frame: .zero)
        let delegate = TestDisplayAdDelegate(onLoad: { XCTFail("Expected configMissing") }, onFailure: { error in
            if case .configMissing = error { exp.fulfill() }
        })
        sticky.delegate = delegate
        sticky.load(placementId: "banner-1")
        wait(for: [exp], timeout: 1.0)
    }

    func testStickyBannerLoadConsentRequired() {
        SDK.configure(
            appId: "test-app",
            placementIds: ["banner-1"],
            attStatus: .denied,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
        let exp = expectation(description: "sticky consent required")
        let sticky = StickyBannerAdView(frame: .zero)
        let delegate = TestDisplayAdDelegate(onLoad: { XCTFail("Expected consentRequired") }, onFailure: { error in
            if case .consentRequired = error { exp.fulfill() }
        })
        sticky.delegate = delegate
        sticky.load(placementId: "banner-1")
        wait(for: [exp], timeout: 1.0)
    }

    func testStickyBannerPositionTop() {
        let sticky = StickyBannerAdView(frame: .zero)
        sticky.position = .top
        XCTAssertEqual(sticky.position, .top)
    }

    func testStickyBannerPositionBottom() {
        let sticky = StickyBannerAdView(frame: .zero)
        sticky.position = .top
        XCTAssertEqual(sticky.position, .top)
        sticky.position = .bottom
        XCTAssertEqual(sticky.position, .bottom)
    }

    // MARK: - Shared pipeline

    func testSharedPipelineWithDifferentSizes() {
        let bannerExp = expectation(description: "banner load")
        let mrecExp = expectation(description: "mrec load")
        let banner = BannerAdView(frame: .zero)
        let mrec = MRECAdView(frame: .zero)
        let bannerDelegate = Phase2TestBannerDelegate(onLoad: { bannerExp.fulfill() }, onFailure: { _ in XCTFail("Banner should succeed") })
        let mrecDelegate = TestDisplayAdDelegate(onLoad: { mrecExp.fulfill() }, onFailure: { _ in XCTFail("MREC should succeed") })
        banner.delegate = bannerDelegate
        mrec.delegate = mrecDelegate
        banner.load(placementId: "banner-1")
        mrec.load(placementId: "mrec-1")
        wait(for: [bannerExp, mrecExp], timeout: 2.0)
        XCTAssertEqual(SDKConstants.bannerWidth, 320)
        XCTAssertEqual(SDKConstants.bannerHeight, 50)
        XCTAssertEqual(SDKConstants.mrecWidth, 300)
        XCTAssertEqual(SDKConstants.mrecHeight, 250)
    }
}

// Run via Xcode ⌘U or: swift test (from package root with iOS Simulator destination)

private final class Phase2TestBannerDelegate: BannerAdDelegate {
    let onLoad: () -> Void
    let onFailure: (SDKAdError) -> Void
    init(onLoad: @escaping () -> Void, onFailure: @escaping (SDKAdError) -> Void) {
        self.onLoad = onLoad
        self.onFailure = onFailure
    }
    func bannerAdDidLoad(_ banner: BannerAdView) { onLoad() }
    func bannerAd(_ banner: BannerAdView, didFailWithError error: SDKAdError) { onFailure(error) }
    func bannerAdDidReceiveClick(_ banner: BannerAdView) {}
}

private final class TestDisplayAdDelegate: DisplayAdDelegate {
    let onLoad: () -> Void
    let onFailure: (SDKAdError) -> Void
    var onClick: (() -> Void)?
    init(onLoad: @escaping () -> Void, onFailure: @escaping (SDKAdError) -> Void, onClick: (() -> Void)? = nil) {
        self.onLoad = onLoad
        self.onFailure = onFailure
        self.onClick = onClick
    }
    func displayAdDidLoad(_ view: UIView) { onLoad() }
    func displayAd(_ view: UIView, didFailWithError error: SDKAdError) { onFailure(error) }
    func displayAdDidReceiveClick(_ view: UIView) { onClick?() }
}
