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
        .library(name: "Finite Macro", targets: ["Finite Macro"]),
        .library(name: "Finite", targets: ["Finite"]),
        .library(name: "Finite Test Support", targets: ["Finite Test Support"]),
    ],
    traits: [
        .trait(name: "Algebra", description: "Algebra integration", enabledTraits: ["Tagged"]),
        .trait(name: "Polarity", description: "Polarity integration"),
        .trait(name: "Tagged", description: "Tagged integration"),
        .trait(name: "Iterator", description: "Iterator integration", enabledTraits: ["Tagged"]),
        .trait(name: "Syntax", description: "The @Finite macro, built with swift-syntax"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/compiler", branch: "main"),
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
        .package(url: "https://github.com/rule-codes/algebra", branch: "main", traits: [.defaults, "Syntax"]),
        .package(url: "https://github.com/rule-codes/polarity", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .testTarget(
            name: "Finite Macro Tests",
            dependencies: [
                .target(name: "Finite Macro"),
                .target(name: "Finite Macro Plugin"),
                .product(name: "SwiftParser", package: "swift-syntax", condition: .when(traits: ["Syntax"])),
            ]
        ),
        .target(
            name: "Finite Macro",
            dependencies: [
                .target(name: "Finite Macro Plugin"),
                .target(name: "Finite"),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Syntax"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Syntax"])),
            ]
        ),
        .macro(
            name: "Finite Macro Plugin",
            dependencies: [
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax", condition: .when(traits: ["Syntax"])),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax", condition: .when(traits: ["Syntax"])),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax", condition: .when(traits: ["Syntax"])),
                .product(name: "SwiftSyntax", package: "swift-syntax", condition: .when(traits: ["Syntax"])),
                .product(name: "Algebra Shape Syntax", package: "algebra", condition: .when(traits: ["Syntax"])),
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
                .product(name: "Iterator", package: "iterator", condition: .when(traits: ["Iterator"])),
                .product(name: "Algebra", package: "algebra", condition: .when(traits: ["Algebra"])),
                .product(name: "Polarity", package: "polarity", condition: .when(traits: ["Polarity"])),
            ],
            path: "Sources/Finite"
        ),

        .target(
            name: "Finite Test Support",
            dependencies: [
                .target(name: "Finite")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Finite Tests",
            dependencies: [
                .target(name: "Finite"),
                .target(name: "Finite Test Support"),
                .product(name: "Algebra", package: "algebra", condition: .when(traits: ["Algebra"])),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Polarity", package: "polarity", condition: .when(traits: ["Polarity"])),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Compiler Test Support", package: "compiler"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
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
