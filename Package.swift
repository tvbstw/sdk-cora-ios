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
            url: "https://github.com/tvbstw/sdk-cora-ios/releases/download/1.3.0/CORAIdentitySDK.xcframework.zip",
            checksum: "cf5aca29b754e2c2fdf3621ad9e1025acebf1ba5eb585aeee2f60c90ebaa9607"
        ),
        .binaryTarget(
            name: "CORACampaigns",
            url: "https://github.com/tvbstw/sdk-cora-ios/releases/download/1.3.0/CORACampaigns.xcframework.zip",
            checksum: "bab17ff7c894fbf2cad9719fff0b34b8c29c38b915a2d84ab4f36edfb75c2605"
        ),
    ]
)
