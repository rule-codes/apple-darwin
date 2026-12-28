# apple-darwin

Not affiliated with or endorsed by Apple.

Use this package when you need what Darwin offers beyond POSIX: kqueue, file cloning, extended attributes, sysctl, the images and sections dyld has loaded, and Spotlight metadata attribute names.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/apple-darwin", branch: "main")`
- `.product(name: "Apple Darwin", package: "apple-darwin")`
- `.product(name: "Apple Darwin Kernel", package: "apple-darwin")`
- `.product(name: "Apple Darwin Kernel Event", package: "apple-darwin")`
- `.product(name: "Apple Darwin Kernel Process", package: "apple-darwin")`
- `.product(name: "Apple Darwin Kernel System", package: "apple-darwin")`
- `.product(name: "Apple Darwin Kernel Time", package: "apple-darwin")`
- `.product(name: "Apple Darwin Loader", package: "apple-darwin")`, which needs `traits: ["Loader"]` on the `.package` line
- `.product(name: "Apple Darwin Memory", package: "apple-darwin")`
- `.product(name: "Apple Darwin Metadata", package: "apple-darwin")`

## Products

- `Apple Darwin` (library)
- `Apple Darwin Kernel` (library)
- `Apple Darwin Kernel Event` (library)
- `Apple Darwin Kernel Process` (library)
- `Apple Darwin Kernel System` (library)
- `Apple Darwin Kernel Time` (library)
- `Apple Darwin Loader` (library)
- `Apple Darwin Memory` (library)
- `Apple Darwin Metadata` (library)

## Traits

- `Loader`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Apple_Darwin

- `Apple.Darwin` (enum)
- `Apple.Darwin.Kernel` (enum)

### Apple_Darwin_Kernel

- `Apple.Darwin.File` (enum)
- `Apple.Darwin.Kernel.Thread` (enum)
- `Apple.Darwin.Mount` (struct)
- `Apple.Darwin.Mount.Options` (struct)

### Apple_Darwin_Loader

- `Apple.Darwin.Loader` (enum)

### Apple_Darwin_Memory

- `Apple.Darwin.Memory` (enum)
- `Apple.Darwin.Memory.Allocation` (enum)

### Apple_Darwin_Metadata

- `Apple.Darwin.Metadata` (enum)
- `Apple.Darwin.Metadata.Attribute` (struct)
- `Apple.Darwin.Metadata.Extended` (struct)
