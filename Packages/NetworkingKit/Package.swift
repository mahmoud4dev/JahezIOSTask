// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "NetworkingKit",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "NetworkingKit", targets: ["NetworkingKit"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "NetworkingKit",
            dependencies: [],
            path: "Sources/NetworkingKit",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
