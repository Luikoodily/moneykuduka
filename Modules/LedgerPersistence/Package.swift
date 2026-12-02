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
        .package(url: "https://github.com/groue/GRDB.swift.git", exact: "7.12.1"),
    ],
    targets: [
        .target(
            name: "LedgerPersistence",
            dependencies: [
                "LedgerDomain",
                .product(name: "GRDB", package: "GRDB"),
            ],
            resources: [
                .copy("schema.sql"),
            ]
        ),
        .testTarget(
            name: "LedgerPersistenceTests",
            dependencies: [
                "LedgerPersistence",
                .product(name: "GRDB", package: "GRDB"),
            ]
        ),
    ]
)
