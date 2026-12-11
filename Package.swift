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
            url: "https://github.com/tvbstw/sdk-cora-ios/releases/download/1.4.0/CORAIdentitySDK.xcframework.zip",
            checksum: "a11b6cad701261018639c21fdeae54a5ab766abf922be77f2dfcc7bd6e524af3"
        ),
        .binaryTarget(
            name: "CORACampaigns",
            url: "https://github.com/tvbstw/sdk-cora-ios/releases/download/1.4.0/CORACampaigns.xcframework.zip",
            checksum: "ec2ec26ba85cbde59e8c65435309007c6e6d15c58bdd835801931266803195e7"
        ),
    ]
)
