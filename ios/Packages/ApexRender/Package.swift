// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ApexRender",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "ApexRender",
            targets: ["ApexRender"]
        )
    ],
    dependencies: [
        .package(path: "../ApexCore"),
        .package(path: "../ApexMedia")
    ],
    targets: [
        .target(
            name: "ApexRender",
            dependencies: ["ApexCore", "ApexMedia"],
            resources: [
                .copy("Shaders/ApexShaders.metal"),
                .copy("Shaders/ApexVisualLibrary.metal"),
                .copy("Resources/WatermarkMark.png")
            ]
        ),
        .testTarget(
            name: "ApexRenderTests",
            dependencies: ["ApexRender", "ApexCore", "ApexMedia"]
        )
    ]
)
