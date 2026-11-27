// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LedgerFeatures",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "LedgerFeatures", targets: ["LedgerFeatures"]),
    ],
    dependencies: [
        .package(path: "../LedgerDomain"),
        .package(path: "../LedgerDesign"),
        .package(path: "../LedgerPersistence"),
    ],
    targets: [
        .target(
            name: "LedgerFeatures",
            dependencies: ["LedgerDomain", "LedgerDesign", "LedgerPersistence"]
        ),
        .testTarget(
            name: "LedgerFeaturesTests",
            dependencies: ["LedgerFeatures"]
        ),
    ]
)
