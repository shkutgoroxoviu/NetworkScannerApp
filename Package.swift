// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "NetworkScannerApp",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "NetworkScannerApp",
            targets: ["NetworkScannerApp"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "NetworkScannerApp",
            dependencies: []
        )
    ]
)

