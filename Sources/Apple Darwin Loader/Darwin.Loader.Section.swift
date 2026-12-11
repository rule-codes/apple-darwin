#if Loader
    #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

        public import Apple_Darwin
        public import Loader_Vocabulary
        internal import Tagged
        internal import Cardinal
        internal import Ordinal
        internal import Darwin.Mach
        internal import MachO

        extension Apple_Darwin::Darwin.Loader {

            public enum Section: Sendable {}
        }

        extension Apple_Darwin::Darwin.Loader.Section {

            public typealias Name = Loader.Section.Name

            public typealias Bounds = Loader.Section.Bounds
        }

        extension Apple_Darwin::Darwin.Loader.Section {

            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: getsectiondata returns a pointer into a mapped image; the closure borrows it for the call only.
            public static func withDataBytes<R: ~Copyable>(
                for name: Name,
                in header: Apple_Darwin::Darwin.Loader.Image.Header,
                _ body: (UnsafeRawBufferPointer) -> R
            ) -> R? {
                guard let machO = name.machO else {
                    return nil
                }

                var size: CUnsignedLong = 0

                guard
                    let start = unsafe getsectiondata(
                        header.header64,
                        machO.segment.utf8Start,
                        machO.section.utf8Start,
                        &size
                    ), size > 0
                else {
                    return nil
                }

                let buffer = unsafe UnsafeRawBufferPointer(
                    start: start,
                    count: Int(clamping: size)
                )

                return unsafe body(buffer)
            }

            public static func withData<R: ~Copyable>(
                for name: Name,
                in header: Apple_Darwin::Darwin.Loader.Image.Header,
                _ body: (Bounds) -> R
            ) -> R? {
                guard let machO = name.machO else {
                    return nil
                }

                var size: CUnsignedLong = 0

                guard
                    let start = unsafe getsectiondata(
                        header.header64,
                        machO.segment.utf8Start,
                        machO.section.utf8Start,
                        &size
                    ), size > 0
                else {
                    return nil
                }

                let buffer = unsafe UnsafeRawBufferPointer(
                    start: start,
                    count: Int(clamping: size)
                )

                let bounds = unsafe Bounds(
                    // swift-linter:disable:next raw value access
                    // REASON: a section's bounds start from the address of its image's Mach-O header, which the header's raw value is.
                    imageAddress: header.rawValue,
                    buffer: buffer
                )

                return body(bounds)
            }

            public static func data(
                for name: Name,
                in header: Apple_Darwin::Darwin.Loader.Image.Header
            ) -> Bounds? {
                withData(for: name, in: header) { bounds in
                    bounds
                }
            }
        }

        extension Apple_Darwin::Darwin.Loader.Section {

            public static func all(_ name: Name) -> AllSectionsSequence {
                AllSectionsSequence(name: name)
            }
        }

    #endif
#endif
