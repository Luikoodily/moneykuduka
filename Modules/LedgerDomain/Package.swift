// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LedgerDomain",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "LedgerDomain", targets: ["LedgerDomain"]),
    ],
    targets: [
        .target(name: "LedgerDomain"),
        .testTarget(name: "LedgerDomainTests", dependencies: ["LedgerDomain"]),
    ]
)
