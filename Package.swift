// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "darwin-standard",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Darwin Kernel Standard",
            targets: ["Darwin Kernel Standard"]
        ),
        .library(
            name: "Darwin Kernel Event Standard",
            targets: ["Darwin Kernel Event Standard"]
        ),
        .library(
            name: "Darwin Kernel System Standard",
            targets: ["Darwin Kernel System Standard"]
        ),
        .library(
            name: "Darwin Kernel Time Standard",
            targets: ["Darwin Kernel Time Standard"]
        ),
        .library(
            name: "Darwin Loader Standard",
            targets: ["Darwin Loader Standard"]
        ),
        .library(
            name: "Darwin Memory Standard",
            targets: ["Darwin Memory Standard"]
        ),
        .library(
            name: "Darwin Metadata Standard",
            targets: ["Darwin Metadata Standard"]
        ),
        .library(
            name: "Darwin Kernel Standard Test Support",
            targets: ["Darwin Kernel Standard Test Support"]
        ),
    ],
    traits: [
        .trait(name: "Loader", description: "Dynamic library loader (dyld/dlopen)")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/time",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/loader-vocabulary",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/string",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/error",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/random",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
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
            url: "https://github.com/rule-codes/cpu",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/iso-9945",
            branch: "main",
            traits: [.trait(name: "Loader", condition: .when(traits: ["Loader"]))]
        ),
    ],
    targets: [

        .target(
            name: "Darwin Standard Core",
            dependencies: [
                .product(name: "ISO 9945 Core", package: "iso-9945")
            ]
        ),

        .target(
            name: "Darwin Kernel Shims",
            dependencies: []
        ),
        .target(
            name: "Darwin Memory Shims",
            dependencies: []
        ),

        .target(
            name: "Darwin Kernel Standard",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .target(name: "Darwin Standard Core"),
                .target(name: "Darwin Kernel Shims"),
                .product(name: "Random", package: "random"),
                .product(name: "Time", package: "time"),
                .product(name: "Error", package: "error"),
                .product(name: "ISO 9945 Kernel", package: "iso-9945"),
            ]
        ),

        .target(
            name: "Darwin Kernel Event Standard",
            dependencies: [
                .target(name: "Darwin Standard Core"),
                .target(name: "Darwin Kernel Time Standard"),
                .product(name: "Error", package: "error"),
                .product(name: "ISO 9945 Kernel", package: "iso-9945"),
            ]
        ),

        .target(
            name: "Darwin Kernel System Standard",
            dependencies: [
                .target(name: "Darwin Kernel Standard"),
                .product(name: "CPU", package: "cpu"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Cardinal", package: "cardinal"),
            ]
        ),

        .target(
            name: "Darwin Kernel Time Standard",
            dependencies: [
                .target(name: "Darwin Standard Core")
            ]
        ),

        .target(
            name: "Darwin Loader Standard",
            dependencies: [
                .target(name: "Darwin Standard Core"),
                .target(name: "Darwin Kernel Shims"),
                .product(name: "Loader Vocabulary", package: "loader-vocabulary"),
                .product(name: "String", package: "string"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "ISO 9945 Core", package: "iso-9945"),
                .product(name: "ISO 9945 Loader", package: "iso-9945"),
            ]
        ),

        .target(
            name: "Darwin Memory Standard",
            dependencies: [
                .target(name: "Darwin Standard Core"),
                .target(name: "Darwin Memory Shims"),
            ]
        ),

        .target(
            name: "Darwin Metadata Standard",
            dependencies: [
                .target(name: "Darwin Standard Core")
            ]
        ),

        .target(
            name: "Darwin Kernel Standard Test Support",
            dependencies: [
                .target(name: "Darwin Kernel Standard")
            ],
            path: "Tests/Support"
        ),

        .testTarget(
            name: "Darwin Kernel Standard Tests",
            dependencies: [
                .target(name: "Darwin Kernel Standard"),
                .product(name: "Error", package: "error"),
            ]
        ),
        .testTarget(
            name: "Darwin Kernel Event Standard Tests",
            dependencies: [
                .target(name: "Darwin Kernel Event Standard"),
                .target(name: "Darwin Standard Core"),
                .product(name: "ISO 9945 Kernel Test Support", package: "iso-9945"),
            ]
        ),
        .testTarget(
            name: "Darwin Kernel System Standard Tests",
            dependencies: [
                .target(name: "Darwin Kernel System Standard"),
                .product(name: "ISO 9945 Kernel System", package: "iso-9945"),
            ]
        ),
        .testTarget(
            name: "Darwin Memory Standard Tests",
            dependencies: [
                .target(name: "Darwin Memory Standard"),
                .target(name: "Darwin Standard Core"),
            ]
        ),
        .testTarget(
            name: "Darwin Metadata Standard Tests",
            dependencies: [
                .target(name: "Darwin Metadata Standard")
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
