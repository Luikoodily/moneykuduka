// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LedgerPersistence",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "LedgerPersistence", targets: ["LedgerPersistence"]),
    ],
    dependencies: [
        .package(path: "../LedgerDomain"),
    ],
    targets: [
        .target(
            name: "LedgerPersistence",
            dependencies: ["LedgerDomain"]
        ),
        .testTarget(
            name: "LedgerPersistenceTests",
            dependencies: ["LedgerPersistence"]
        ),
    ]
)
