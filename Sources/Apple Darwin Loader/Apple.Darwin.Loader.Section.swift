#if Loader
    #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

        public import Apple_Darwin
        public import Loader
        internal import Tagged
        internal import Cardinal
        internal import Ordinal
        internal import Darwin.Mach
        internal import MachO

        extension Apple.Darwin.Loader {

            public enum Section: Sendable {}
        }

        extension Apple.Darwin.Loader.Section {

            @unsafe
            public static func withDataBytes<R: ~Copyable>(
                for name: Loader.Section.Name,
                in header: Apple.Darwin.Loader.Image.Header,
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
                for name: Loader.Section.Name,
                in header: Apple.Darwin.Loader.Image.Header,
                _ body: (Loader.Section.Bounds) -> R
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

                let bounds = unsafe Loader.Section.Bounds(
                    imageAddress: header.address,
                    buffer: buffer
                )

                return body(bounds)
            }

            public static func data(
                for name: Loader.Section.Name,
                in header: Apple.Darwin.Loader.Image.Header
            ) -> Loader.Section.Bounds? {
                withData(for: name, in: header) { bounds in
                    bounds
                }
            }
        }

        extension Apple.Darwin.Loader.Section {

            public static func all(_ name: Loader.Section.Name) -> AllSectionsSequence {
                AllSectionsSequence(name: name)
            }
        }

    #endif
#endif
