// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "DeskPersistence",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "DeskPersistence", targets: ["DeskPersistence"])
    ],
    dependencies: [
        .package(path: "../DeskCore")
    ],
    targets: [
        .target(
            name: "DeskPersistence",
            dependencies: [
                .product(name: "DeskCore", package: "DeskCore")
            ]
        ),
        .testTarget(
            name: "DeskPersistenceTests",
            dependencies: ["DeskPersistence", "DeskCore"]
        )
    ]
)

