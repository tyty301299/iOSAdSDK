import XCTest
@testable import iOSAdSDK

final class ConfigTests: XCTestCase {

    override func tearDown() {
        super.tearDown()
        // Clear config so other tests start clean (SDK doesn't provide reset; we test configure only)
    }

    func testConfigureWithValidParamsCallsCompletionWithTrue() {
        let exp = expectation(description: "completion")
        SDK.configure(
            appId: "app-1",
            placementIds: ["pl-1", "pl-2"],
            attStatus: .authorized,
            consentString: nil,
            baseURL: nil,
            verbose: false
        ) { success in
            XCTAssertTrue(success)
            exp.fulfill()
        }
        wait(for: [exp], timeout: 1.0)
        XCTAssertNotNil(SDK.current)
        XCTAssertEqual(SDK.current?.appId, "app-1")
        XCTAssertEqual(SDK.current?.placementIds, ["pl-1", "pl-2"])
        XCTAssertEqual(SDK.current?.attStatus, .authorized)
    }

    func testConfigureWithEmptyAppIdCallsCompletionWithFalse() {
        let exp = expectation(description: "completion")
        SDK.configure(
            appId: "",
            placementIds: ["pl-1"],
            attStatus: .notDetermined,
            consentString: nil,
            baseURL: nil,
            verbose: false
        ) { success in
            XCTAssertFalse(success)
            exp.fulfill()
        }
        wait(for: [exp], timeout: 1.0)
    }

    func testConfigureWithEmptyPlacementIdsCallsCompletionWithFalse() {
        let exp = expectation(description: "completion")
        SDK.configure(
            appId: "app-1",
            placementIds: [],
            attStatus: .denied,
            consentString: nil,
            baseURL: nil,
            verbose: false
        ) { success in
            XCTAssertFalse(success)
            exp.fulfill()
        }
        wait(for: [exp], timeout: 1.0)
    }

    func testCanRequestPersonalizedAdsWhenAuthorized() {
        let config = SDKConfiguration(
            appId: "app",
            placementIds: ["pl"],
            attStatus: .authorized,
            consentString: nil,
            baseURL: nil,
            verbose: false
        )
        XCTAssertTrue(config.canRequestPersonalizedAds)
    }

    func testCanRequestPersonalizedAdsWhenDenied() {
        let config = SDKConfiguration(
            appId: "app",
            placementIds: ["pl"],
            attStatus: .denied,
            consentString: nil,
            baseURL: nil,
            verbose: false
        )
        XCTAssertFalse(config.canRequestPersonalizedAds)
    }

    func testCanRequestPersonalizedAdsWhenRestricted() {
        let config = SDKConfiguration(
            appId: "app",
            placementIds: ["pl"],
            attStatus: .restricted,
            consentString: nil,
            baseURL: nil,
            verbose: false
        )
        XCTAssertFalse(config.canRequestPersonalizedAds)
    }

    func testCanRequestPersonalizedAdsWhenNotDetermined() {
        let config = SDKConfiguration(
            appId: "app",
            placementIds: ["pl"],
            attStatus: .notDetermined,
            consentString: nil,
            baseURL: nil,
            verbose: false
        )
        XCTAssertFalse(config.canRequestPersonalizedAds)
    }

    func testConfigurationUsesDefaultBaseURLWhenNil() {
        let config = SDKConfiguration(
            appId: "app",
            placementIds: ["pl"],
            attStatus: .authorized,
            consentString: nil,
            baseURL: nil,
            verbose: false
        )
        XCTAssertEqual(config.baseURL, SDKConstants.defaultBaseURL)
    }

    func testConfigurationUsesProvidedBaseURL() {
        let customURL = "https://custom.ads.com/v2"
        let config = SDKConfiguration(
            appId: "app",
            placementIds: ["pl"],
            attStatus: .authorized,
            consentString: nil,
            baseURL: customURL,
            verbose: true
        )
        XCTAssertEqual(config.baseURL, customURL)
        XCTAssertTrue(config.verbose)
    }
}
