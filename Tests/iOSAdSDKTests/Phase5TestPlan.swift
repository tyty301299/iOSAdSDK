import XCTest
@testable import iOSAdSDK

// MARK: - Phase 5 Tests: Native & Native Banner (data-only; app renders)
//
// Native: load success → delegate receives NativeAdData with expected fields; load failure (config missing, invalid placement, consent required).
// Native Banner: load success → delegate receives native banner payload; load failure (same error paths).
// No UI; delegate callbacks and data assertions only.

final class Phase5Tests: XCTestCase {

    private let nativePlacementId = "native-1"
    private let nativeBannerPlacementId = "native-banner-1"

    override func setUp() {
        super.setUp()
        SDK.configure(
            appId: "test-app",
            placementIds: ["banner-1", "native-1", "native-banner-1"],
            attStatus: .authorized,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
    }

    // MARK: - Native load

    func testNativeLoadSuccessInvokesDelegateWithData() {
        let exp = expectation(description: "native load success")
        var receivedData: NativeAdData?
        let ad = NativeAd()
        let delegate = TestNativeAdDelegate(
            onLoad: { _, data in
                receivedData = data
                exp.fulfill()
            },
            onFailure: { _ in XCTFail("Expected success") }
        )
        ad.delegate = delegate
        ad.load(placementId: nativePlacementId)
        wait(for: [exp], timeout: 2.0)
        XCTAssertNotNil(receivedData)
        XCTAssertEqual(receivedData?.headline, "Ad Title")
        XCTAssertEqual(receivedData?.body, "Ad description text for the native ad. Publishers render this in their own view.")
        XCTAssertEqual(receivedData?.ctaText, "Learn More")
        XCTAssertEqual(receivedData?.imageURL, "https://example.com/mock-native-image.png")
        XCTAssertEqual(receivedData?.clickURL, "https://example.com/native-click")
    }

    func testNativeLoadFailureInvalidPlacement() {
        let exp = expectation(description: "native load failure invalid placement")
        let ad = NativeAd()
        let delegate = TestNativeAdDelegate(
            onLoad: { _, _ in XCTFail("Expected failure") },
            onFailure: { error in
                if case .invalidPlacement = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: "nonexistent")
        wait(for: [exp], timeout: 1.0)
    }

    func testNativeLoadConfigMissing() {
        SDK.resetForTesting()
        let exp = expectation(description: "native config missing")
        let ad = NativeAd()
        let delegate = TestNativeAdDelegate(
            onLoad: { _, _ in XCTFail("Expected configMissing") },
            onFailure: { error in
                if case .configMissing = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: nativePlacementId)
        wait(for: [exp], timeout: 1.0)
    }

    func testNativeLoadConsentRequired() {
        SDK.configure(
            appId: "test-app",
            placementIds: [nativePlacementId],
            attStatus: .denied,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
        let exp = expectation(description: "native consent required")
        let ad = NativeAd()
        let delegate = TestNativeAdDelegate(
            onLoad: { _, _ in XCTFail("Expected consentRequired") },
            onFailure: { error in
                if case .consentRequired = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: nativePlacementId)
        wait(for: [exp], timeout: 1.0)
    }

    // MARK: - Native Banner load

    func testNativeBannerLoadSuccessInvokesDelegateWithData() {
        let exp = expectation(description: "native banner load success")
        var receivedData: NativeAdData?
        let ad = NativeBannerAd()
        let delegate = TestNativeBannerAdDelegate(
            onLoad: { _, data in
                receivedData = data
                exp.fulfill()
            },
            onFailure: { _ in XCTFail("Expected success") }
        )
        ad.delegate = delegate
        ad.load(placementId: nativeBannerPlacementId)
        wait(for: [exp], timeout: 2.0)
        XCTAssertNotNil(receivedData)
        XCTAssertEqual(receivedData?.headline, "Ad")
        XCTAssertEqual(receivedData?.body, "Sponsored.")
        XCTAssertEqual(receivedData?.ctaText, "Learn More")
        XCTAssertEqual(receivedData?.imageURL, "https://example.com/mock-native-banner-thumb.png")
        XCTAssertEqual(receivedData?.clickURL, "https://example.com/native-banner-click")
    }

    func testNativeBannerLoadFailureInvalidPlacement() {
        let exp = expectation(description: "native banner load failure invalid placement")
        let ad = NativeBannerAd()
        let delegate = TestNativeBannerAdDelegate(
            onLoad: { _, _ in XCTFail("Expected failure") },
            onFailure: { error in
                if case .invalidPlacement = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: "nonexistent")
        wait(for: [exp], timeout: 1.0)
    }

    func testNativeBannerLoadConfigMissing() {
        SDK.resetForTesting()
        let exp = expectation(description: "native banner config missing")
        let ad = NativeBannerAd()
        let delegate = TestNativeBannerAdDelegate(
            onLoad: { _, _ in XCTFail("Expected configMissing") },
            onFailure: { error in
                if case .configMissing = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: nativeBannerPlacementId)
        wait(for: [exp], timeout: 1.0)
    }

    func testNativeBannerLoadConsentRequired() {
        SDK.configure(
            appId: "test-app",
            placementIds: [nativeBannerPlacementId],
            attStatus: .denied,
            consentString: nil,
            baseURL: nil,
            verbose: false,
            completion: nil
        )
        let exp = expectation(description: "native banner consent required")
        let ad = NativeBannerAd()
        let delegate = TestNativeBannerAdDelegate(
            onLoad: { _, _ in XCTFail("Expected consentRequired") },
            onFailure: { error in
                if case .consentRequired = error { exp.fulfill() }
            }
        )
        ad.delegate = delegate
        ad.load(placementId: nativeBannerPlacementId)
        wait(for: [exp], timeout: 1.0)
    }
}

// MARK: - Test delegates

private final class TestNativeAdDelegate: NativeAdDelegate {
    let onLoad: (NativeAd, NativeAdData) -> Void
    let onFailure: (SDKAdError) -> Void

    init(onLoad: @escaping (NativeAd, NativeAdData) -> Void, onFailure: @escaping (SDKAdError) -> Void) {
        self.onLoad = onLoad
        self.onFailure = onFailure
    }

    func nativeAdDidLoad(_ ad: NativeAd, data: NativeAdData) { onLoad(ad, data) }
    func nativeAd(_ ad: NativeAd, didFailWithError error: SDKAdError) { onFailure(error) }
}

private final class TestNativeBannerAdDelegate: NativeBannerAdDelegate {
    let onLoad: (NativeBannerAd, NativeAdData) -> Void
    let onFailure: (SDKAdError) -> Void

    init(onLoad: @escaping (NativeBannerAd, NativeAdData) -> Void, onFailure: @escaping (SDKAdError) -> Void) {
        self.onLoad = onLoad
        self.onFailure = onFailure
    }

    func nativeBannerAdDidLoad(_ ad: NativeBannerAd, data: NativeAdData) { onLoad(ad, data) }
    func nativeBannerAd(_ ad: NativeBannerAd, didFailWithError error: SDKAdError) { onFailure(error) }
}
