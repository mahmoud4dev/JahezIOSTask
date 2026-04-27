// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CommonModule",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "CommonModule", targets: ["CommonModule"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "CommonModule",
            dependencies: [],
            path: "Sources/CommonModule"
        ),
    ]
)
