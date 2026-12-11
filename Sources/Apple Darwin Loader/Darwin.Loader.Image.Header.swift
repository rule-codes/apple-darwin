#if Loader
    #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

        public import Apple_Darwin
        internal import Darwin.Mach
        internal import MachO

        extension Apple_Darwin::Darwin.Loader.Image {

            @safe
            public struct Header: Sendable, Equatable {

                // SAFETY: the address of a Mach-O header that dyld has mapped; the header is never
                // written after the image is loaded, and the value itself is never mutated after init.
                @unsafe
                // swift-linter:disable:next unsafe pointer in public signature
                // REASON: the header is an address dyld has mapped; no span covers it, since its extent is unknown until parsed.
                nonisolated(unsafe) public let rawValue: UnsafeRawPointer

                @unsafe
                @inlinable
                // swift-linter:disable:next unsafe pointer in public signature
                // REASON: the header is an address dyld has mapped; no span covers it, since its extent is unknown until parsed.
                public init(rawValue: UnsafeRawPointer) {
                    unsafe self.rawValue = rawValue
                }
            }
        }

        extension Apple_Darwin::Darwin.Loader.Image.Header {

            public var isInSharedCache: Bool {
                let header64 = unsafe rawValue.assumingMemoryBound(to: mach_header_64.self)
                return unsafe (header64.pointee.flags & UInt32(MH_DYLIB_IN_CACHE)) != 0
            }

            @inlinable
            public static func == (lhs: Self, rhs: Self) -> Bool {
                unsafe lhs.rawValue == rhs.rawValue
            }
        }

        extension Apple_Darwin::Darwin.Loader.Image.Header {

            @unsafe
            internal var header64: UnsafePointer<mach_header_64> {
                unsafe rawValue.assumingMemoryBound(to: mach_header_64.self)
            }
        }

    #endif
#endif
