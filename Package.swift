// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "apple-darwin",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Apple Darwin", targets: ["Apple Darwin"]),
        .library(
            name: "Apple Darwin Kernel",
            targets: ["Apple Darwin Kernel"]
        ),
        .library(
            name: "Apple Darwin Kernel Event",
            targets: ["Apple Darwin Kernel Event"]
        ),
        .library(
            name: "Apple Darwin Kernel Process",
            targets: ["Apple Darwin Kernel Process"]
        ),
        .library(
            name: "Apple Darwin Kernel System",
            targets: ["Apple Darwin Kernel System"]
        ),
        .library(
            name: "Apple Darwin Kernel Time",
            targets: ["Apple Darwin Kernel Time"]
        ),
        .library(
            name: "Apple Darwin Loader",
            targets: ["Apple Darwin Loader"]
        ),
        .library(
            name: "Apple Darwin Memory",
            targets: ["Apple Darwin Memory"]
        ),
        .library(
            name: "Apple Darwin Metadata",
            targets: ["Apple Darwin Metadata"]
        ),
        .library(
            name: "Apple Darwin Memory Shims",
            targets: ["Apple Darwin Memory Shims"]
        ),
    ],
    traits: [
        .trait(name: "Loader", description: "Dynamic library loader (dyld/dlopen)")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/apple-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/clock", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/time",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/loader",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/path", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/string",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/error",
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
            url: "https://github.com/rule-codes/difference",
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
            url: "https://github.com/rule-codes/plist",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main",
            traits: ["Map"]
        ),
        .package(
            url: "https://github.com/rule-codes/iso-9945",
            branch: "main",
            traits: ["File", "Socket", .trait(name: "Loader", condition: .when(traits: ["Loader"]))]
        ),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [

        .target(
            name: "Apple Darwin",
            dependencies: [
                .product(name: "Apple", package: "apple-publications")
            ]
        ),

        .target(
            name: "Darwin Kernel Shims",
            dependencies: []
        ),
        .target(
            name: "Apple Darwin Memory Shims",
            dependencies: []
        ),

        .target(
            name: "Apple Darwin Kernel",
            dependencies: [
                .product(name: "String", package: "string"),
                .target(name: "Apple Darwin"),
                .target(name: "Darwin Kernel Shims"),
                .product(name: "Clock", package: "clock"),
                .product(name: "Time", package: "time"),
                .product(name: "Error", package: "error"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Socket", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Socket Address", package: "iso-9945"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),

        .target(
            name: "Apple Darwin Kernel Event",
            dependencies: [
                .target(name: "Apple Darwin"),
                .target(name: "Apple Darwin Kernel Time"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Error", package: "error"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),

        .target(
            name: "Apple Darwin Kernel Process",
            dependencies: [
                .target(name: "Apple Darwin"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Error", package: "error"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "Path", package: "path"),
                .product(name: "Time", package: "time"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),

        .target(
            name: "Apple Darwin Kernel System",
            dependencies: [
                .target(name: "Apple Darwin Kernel"),
                .product(name: "CPU", package: "cpu"),
                .product(name: "Memory", package: "memory"),
            ]
        ),

        .target(
            name: "Apple Darwin Kernel Time",
            dependencies: [
                .target(name: "Apple Darwin")
            ]
        ),

        .target(
            name: "Apple Darwin Loader",
            dependencies: [
                .target(name: "Apple Darwin"),
                .target(name: "Darwin Kernel Shims"),
                .product(name: "Loader", package: "loader", condition: .when(traits: ["Loader"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Loader"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Loader"])),
                .product(name: "Difference", package: "difference", condition: .when(traits: ["Loader"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Loader"])),
                .product(name: "ISO 9945", package: "iso-9945", condition: .when(traits: ["Loader"])),
                .product(name: "ISO 9945 Loader", package: "iso-9945", condition: .when(traits: ["Loader"])),
            ]
        ),

        .target(
            name: "Apple Darwin Memory",
            dependencies: [
                .target(name: "Apple Darwin"),
                .target(name: "Apple Darwin Memory Shims"),
                .product(name: "Cardinal", package: "cardinal"),
            ]
        ),

        .target(
            name: "Apple Darwin Metadata",
            dependencies: [
                .target(name: "Apple Darwin"),
                .target(name: "Apple Darwin Kernel"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "Plist", package: "plist"),
                .product(name: "String", package: "string"),
            ]
        ),

        .testTarget(
            name: "Apple Darwin Kernel Tests",
            dependencies: [
                .target(name: "Apple Darwin Kernel"),
                .target(name: "Darwin Kernel Shims"),
                .product(name: "Clock", package: "clock"),
                .product(name: "Error", package: "error"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Socket", package: "iso-9945"),
                .product(name: "Path", package: "path"),
                .product(name: "Time", package: "time"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Apple Darwin Kernel Event Tests",
            dependencies: [
                .target(name: "Apple Darwin Kernel Event"),
                .target(name: "Apple Darwin"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Apple Darwin Kernel Process Tests",
            dependencies: [
                .target(name: "Apple Darwin Kernel Process"),
                .product(name: "ISO 9945 Kernel Process", package: "iso-9945"),
            ]
        ),
        .testTarget(
            name: "Apple Darwin Kernel System Tests",
            dependencies: [
                .target(name: "Apple Darwin Kernel System"),
                .product(name: "ISO 9945 Kernel System", package: "iso-9945"),
            ]
        ),
        .testTarget(
            name: "Apple Darwin Loader Tests",
            dependencies: [
                .target(name: "Apple Darwin Loader"),
                .product(name: "Loader", package: "loader", condition: .when(traits: ["Loader"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Loader"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Loader"])),
            ]
        ),
        .testTarget(
            name: "Apple Darwin Memory Tests",
            dependencies: [
                .target(name: "Apple Darwin Memory"),
                .target(name: "Apple Darwin"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Apple Darwin Metadata Tests",
            dependencies: [
                .target(name: "Apple Darwin Metadata"),
                .target(name: "Apple Darwin Kernel"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "Plist", package: "plist"),
                .product(name: "String", package: "string"),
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
