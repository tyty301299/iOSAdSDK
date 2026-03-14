import XCTest
@testable import iOSAdSDK

final class ErrorTests: XCTestCase {

    func testSDKAdErrorCasesExist() {
        let _: SDKAdError = .noFill
        let _: SDKAdError = .configMissing
        let _: SDKAdError = .timeout
        let _: SDKAdError = .invalidPlacement
        let _: SDKAdError = .invalidResponse
        let _: SDKAdError = .consentRequired
        let _: SDKAdError = .networkError(underlying: nil)
        let _: SDKAdError = .adNotReady
        let _: SDKAdError = .frequencyCapped
    }

    func testNetworkErrorWithUnderlying() {
        let err = SDKAdError.networkError(underlying: NSError(domain: "test", code: -1, userInfo: nil))
        if case .networkError(let u) = err {
            XCTAssertNotNil(u)
        } else {
            XCTFail("Expected networkError")
        }
    }

    func testNoFillAndTimeoutAreDistinct() {
        let noFill: SDKAdError = .noFill
        let timeout: SDKAdError = .timeout
        if case .noFill = noFill { } else { XCTFail("Expected noFill") }
        if case .timeout = timeout { } else { XCTFail("Expected timeout") }
    }

    func testInvalidPlacementAndConfigMissingAreDistinct() {
        let invalid: SDKAdError = .invalidPlacement
        let config: SDKAdError = .configMissing
        if case .invalidPlacement = invalid { } else { XCTFail("Expected invalidPlacement") }
        if case .configMissing = config { } else { XCTFail("Expected configMissing") }
    }
}
