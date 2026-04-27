// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MovieListFeature",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "MovieListFeature", targets: ["MovieListFeature"]),
    ],
    dependencies: [
        .package(path: "../CommonModule"),
        .package(path: "../NetworkingKit"),
        .package(path: "../PersistenceKit"),
        .package(url: "https://github.com/onevcat/Kingfisher.git", from: "8.8.1"),
    ],
    targets: [
        .target(
            name: "MovieListFeature",
            dependencies: [
                .product(name: "CommonModule",   package: "CommonModule"),
                .product(name: "NetworkingKit",  package: "NetworkingKit"),
                .product(name: "PersistenceKit", package: "PersistenceKit"),
                .product(name: "Kingfisher",     package: "Kingfisher"),
            ],
            path: "Sources/MovieListFeature",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "MovieListFeatureTests",
            dependencies: [
                .target(name: "MovieListFeature"),
                .product(name: "CommonModule", package: "CommonModule"),
            ],
            path: "Tests/MovieListFeatureTests"
        ),
    ]
)
