// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SwiftLogger",
    platforms: [
        .iOS(.v12),
        .macOS(.v10_14),
        .tvOS(.v12),
        .watchOS(.v5)
    ],
    products: [
        .library(
            name: "SwiftLogger",
            targets: ["SwiftLogger"]
        ),
    ],
    targets: [
        .target(
            name: "SwiftLogger",
            dependencies: []
        ),
        .testTarget(
            name: "SwiftLoggerTests",
            dependencies: ["SwiftLogger"]
        ),
    ]
)
