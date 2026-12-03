// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "CORAIdentitySDK",
    platforms: [.iOS(.v13)],
    products: [
        .library(name: "CORAIdentitySDK", targets: ["CORAIdentitySDK"]),
        .library(name: "CORACampaigns", targets: ["CORACampaigns", "CORAIdentitySDK"]),
    ],
    targets: [
        .binaryTarget(
            name: "CORAIdentitySDK",
            url: "https://github.com/tvbstw/sdk-cora-ios/releases/download/1.2.0/CORAIdentitySDK.xcframework.zip",
            checksum: "2a80c4a6f25fcbf7702180698bcdc78ac7c3c1955c8ee50edbbd5365e5837b11"
        ),
        .binaryTarget(
            name: "CORACampaigns",
            url: "https://github.com/tvbstw/sdk-cora-ios/releases/download/1.2.0/CORACampaigns.xcframework.zip",
            checksum: "bfc1ed274325ed497d03ca7694287847681f589ae2ad490fbbd21a0da2793ee2"
        ),
    ]
)
