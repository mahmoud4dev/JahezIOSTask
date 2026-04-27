// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MovieDetailsFeature",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "MovieDetailsFeature", targets: ["MovieDetailsFeature"]),
    ],
    dependencies: [
        .package(path: "../CommonModule"),
        .package(path: "../NetworkingKit"),
        .package(path: "../PersistenceKit"),
        .package(url: "https://github.com/onevcat/Kingfisher.git", from: "8.8.1"),
    ],
    targets: [
        .target(
            name: "MovieDetailsFeature",
            dependencies: [
                .product(name: "CommonModule",   package: "CommonModule"),
                .product(name: "NetworkingKit",  package: "NetworkingKit"),
                .product(name: "PersistenceKit", package: "PersistenceKit"),
                .product(name: "Kingfisher",     package: "Kingfisher"),
            ],
            path: "Sources/MovieDetailsFeature",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "MovieDetailsFeatureTests",
            dependencies: [
                .target(name: "MovieDetailsFeature"),
                .product(name: "CommonModule", package: "CommonModule"),
            ],
            path: "Tests/MovieDetailsFeatureTests"
        ),
    ]
)
