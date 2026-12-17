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
            url: "https://github.com/tvbstw/sdk-cora-ios/releases/download/1.5.0/CORAIdentitySDK.xcframework.zip",
            checksum: "2a0f255b413ef3fd123bebfb30b9f46de891b8dd7563dd5574534ad66bdfbdd9"
        ),
        .binaryTarget(
            name: "CORACampaigns",
            url: "https://github.com/tvbstw/sdk-cora-ios/releases/download/1.5.0/CORACampaigns.xcframework.zip",
            checksum: "dc57428d53c95fb99c37e5767bcf19a6f4b825a6a295c957978c1592d40e5ba9"
        ),
    ]
)
