// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ApexCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "ApexCore",
            targets: ["ApexCore"]
        )
    ],
    targets: [
        .target(
            name: "ApexCore"
        ),
        .testTarget(
            name: "ApexCoreTests",
            dependencies: ["ApexCore"]
        )
    ]
)
