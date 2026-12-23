// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ascend_native",
    platforms: [.iOS("15.0")],
    products: [
        .library(name: "ascend-native", targets: ["ascend_native"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "ascend_native",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [.process("Resources")]
        )
    ]
)
