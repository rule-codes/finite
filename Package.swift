// swift-tools-version: 6.4

import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "finite",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Finite Macro Core", targets: ["Finite Macro Core"]),
        .library(name: "Finite Macro", targets: ["Finite Macro"]),
        .library(name: "Finite", targets: ["Finite"]),

        .library(name: "Finite Foundation Integration", targets: ["Finite Foundation Integration"]),
        .library(name: "Finite Test Support", targets: ["Finite Test Support"]),
    ],
    traits: [
        .trait(name: "Algebra", description: "Algebra integration", enabledTraits: ["Tagged"]),
        .trait(name: "Polarity", description: "Polarity integration"),
        .trait(name: "Tagged", description: "Tagged integration"),
        .trait(name: "Iterator", description: "Iterator integration", enabledTraits: ["Tagged"]),
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "604.0.0"..<"605.0.0"),
        .package(
            url: "https://github.com/rule-codes/difference",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/iterator",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/algebra", branch: "main"),
        .package(url: "https://github.com/rule-codes/polarity", branch: "main"),
    ],
    targets: [
        .testTarget(
            name: "Finite Macro Tests",
            dependencies: [
                .target(name: "Finite Macro"),
                .target(name: "Finite Macro Core"),
                .product(name: "SwiftParser", package: "swift-syntax"),
            ]
        ),
        .target(
            name: "Finite Macro",
            dependencies: [
                .target(name: "Finite Macro Plugin"),
                .target(name: "Finite"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
            ]
        ),
        .macro(
            name: "Finite Macro Plugin",
            dependencies: [
                .target(name: "Finite Macro Core"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
            ]
        ),
        .target(
            name: "Finite Macro Core",
            dependencies: [
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "Type Algebra Syntax", package: "algebra"),
            ]
        ),
        .target(
            name: "Finite",
            dependencies: [
                .product(name: "Difference", package: "difference"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Algebra", package: "algebra"),
                .product(name: "Polarity", package: "polarity"),
            ],
            path: "Sources/Finite"
        ),

        .target(
            name: "Finite Foundation Integration",
            dependencies: [
                .target(name: "Finite")
            ],
            path: "Sources/Finite Foundation Integration"
        ),
        .target(
            name: "Finite Test Support",
            dependencies: [
                .target(name: "Finite"),
                .product(name: "Index Test Support", package: "index"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Finite Tests",
            dependencies: [
                .target(name: "Finite"),
                .target(name: "Finite Test Support"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Finite Tests",
            resources: [.copy("Fixtures")]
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
