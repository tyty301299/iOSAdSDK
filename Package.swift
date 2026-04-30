// swift-tools-version:5.5
// Version: 1.0.0 — SPM uses git tags for versioning; see README Releasing section.
import PackageDescription

let package = Package(
    name: "iOSAdSDK",
    platforms: [
        .iOS(.v13)
    ],
    products: [
        .library(
            name: "iOSAdSDK",
            type: .dynamic,
            targets: ["iOSAdSDK"]
        ),
    ],
    targets: [
        .target(
            name: "iOSAdSDK",
            path: "Sources/iOSAdSDK"
        ),
        .testTarget(
            name: "iOSAdSDKTests",
            dependencies: ["iOSAdSDK"],
            path: "Tests/iOSAdSDKTests"
        ),
    ]
)
