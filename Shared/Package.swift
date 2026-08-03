// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PickledShared",
    platforms: [
        .iOS(.v17),
        .watchOS(.v10)
    ],
    products: [
        .library(
            name: "PickledShared",
            targets: ["PickledShared"]
        )
    ],
    targets: [
        .target(
            name: "PickledShared",
            resources: [
                .process("Data")
            ]
        ),
        .testTarget(
            name: "PickledSharedTests",
            dependencies: ["PickledShared"]
        )
    ]
)
