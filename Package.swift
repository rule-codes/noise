// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "noise",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [.library(name: "Noise", targets: ["Noise"])],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/point", branch: "main"),
        .package(url: "https://github.com/rule-codes/threefry", branch: "main"),
        .package(url: "https://github.com/rule-codes/vector", branch: "main"),
    ],
    targets: [
        .target(
            name: "Noise",
            dependencies: [
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Point", package: "point"),
                .product(name: "Threefry", package: "threefry"),
                .product(name: "Vector", package: "vector"),
            ]
        ),
        .testTarget(
            name: "Noise Tests",
            dependencies: [
                .target(name: "Noise")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
