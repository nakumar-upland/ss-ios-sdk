// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "SecondStreetSDK",
    platforms: [.iOS(.v13)],
    products: [
        .library(
            name: "SecondStreetSDK",
            targets: ["SecondStreetSDK"]
        )
    ],
    targets: [
        .target(
            name: "SecondStreetSDK",
            path: "Sources/SecondStreetSDK"
        )
    ]
)
