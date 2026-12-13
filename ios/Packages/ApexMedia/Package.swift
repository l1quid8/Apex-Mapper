// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ApexMedia",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "ApexMedia",
            targets: ["ApexMedia"]
        )
    ],
    dependencies: [
        .package(path: "../ApexCore")
    ],
    targets: [
        .target(
            name: "ApexMedia",
            dependencies: ["ApexCore"]
        ),
        .testTarget(
            name: "ApexMediaTests",
            dependencies: ["ApexMedia", "ApexCore"]
        )
    ]
)
