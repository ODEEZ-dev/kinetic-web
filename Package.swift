// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Kinetic",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(name: "Kinetic", targets: ["Kinetic"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-collections.git", from: "1.0.0"),
        .package(url: "https://github.com/RevenueCat/purchases-ios.git", from: "5.0.0")
    ],
    targets: [
        .target(
            name: "Kinetic",
            dependencies: [
                .product(name: "Collections", package: "swift-collections"),
                .product(name: "RevenueCat", package: "purchases-ios")
            ],
            resources: [
                .copy("Resources/MoveNet_Thunder.mlmodelc"),
                .copy("Resources/PrivacyInfo.xcprivacy")
            ]
        ),
        .testTarget(
            name: "KineticTests",
            dependencies: ["Kinetic"]
        )
    ]
)