// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "span",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Span", targets: ["Span"])
    ],
    traits: [
        .trait(name: "Iterator", description: "Iterator integration"),
        .trait(name: "Byte", description: "Byte integration"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/iterator", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),

        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),

        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
    ],
    targets: [
        .testTarget(
            name: "Absorbed swift-memory-span Tests",
            dependencies: [
                .target(name: "Span")
            ],
            path: "Tests/Absorbed swift-memory-span Tests"
        ),
        .testTarget(
            name: "Absorbed swift-memory-iterator Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Iterator", package: "iterator"),
                .target(name: "Span", condition: .when(traits: ["Iterator"])),
            ],
            path: "Tests/Absorbed swift-memory-iterator Tests"
        ),
        .target(
            name: "Span",
            dependencies: [
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
            ],
            path: "Sources/Span"
        ),
        .testTarget(
            name: "Span Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Span"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
            ],
            path: "Tests/Span Tests"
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
