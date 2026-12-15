// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "CORAIdentitySDK",
    platforms: [.iOS(.v13), .tvOS(.v15)],
    products: [
        .library(name: "CORAIdentitySDK", targets: ["CORAIdentitySDK"]),
        .library(name: "CORACampaigns", targets: ["CORACampaigns", "CORAIdentitySDK"]),
    ],
    targets: [
        .binaryTarget(
            name: "CORAIdentitySDK",
            url: "https://github.com/tvbstw/sdk-cora-ios/releases/download/1.4.1/CORAIdentitySDK.xcframework.zip",
            checksum: "a9acfc69214093ff06334fd198440cd31f4b56204320517e2c686683bfb429be"
        ),
        .binaryTarget(
            name: "CORACampaigns",
            url: "https://github.com/tvbstw/sdk-cora-ios/releases/download/1.4.1/CORACampaigns.xcframework.zip",
            checksum: "211ec259de6bd1bf53b4f52548b00c2574b98867c7a0a9a2e3a31ae4e6cdf4b2"
        ),
    ]
)
