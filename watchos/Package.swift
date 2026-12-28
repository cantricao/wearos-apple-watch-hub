// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PulseFlowCore",
    platforms: [
        .watchOS(.v10),
        .macOS(.v14),
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "PulseFlowCore",
            targets: ["PulseFlowCore"]
        )
    ],
    targets: [
        .target(
            name: "PulseFlowCore",
            path: "Sources/PulseFlowCore"
        ),
        .testTarget(
            name: "PulseFlowCoreTests",
            dependencies: ["PulseFlowCore"],
            path: "Tests/PulseFlowCoreTests"
        )
    ]
)
