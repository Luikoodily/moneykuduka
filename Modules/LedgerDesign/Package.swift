// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LedgerDesign",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "LedgerDesign", targets: ["LedgerDesign"]),
    ],
    targets: [
        .target(name: "LedgerDesign"),
        .testTarget(name: "LedgerDesignTests", dependencies: ["LedgerDesign"]),
    ]
)
