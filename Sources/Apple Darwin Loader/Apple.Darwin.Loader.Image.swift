#if Loader
    #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

        public import Apple_Darwin
        public import Difference
        public import Tagged
        import Cardinal
        import Ordinal
        internal import Darwin.Mach
        internal import MachO

        extension Apple.Darwin.Loader {

            public enum Image {}
        }

        extension Apple.Darwin.Loader.Image {

            public static var count: Count {
                Count(_unchecked: Cardinal(UInt(_dyld_image_count())))
            }

            public static func header(at index: Index) -> Header? {
                guard
                    let position = number(of: index),
                    let header = unsafe _dyld_get_image_header(position)
                else {
                    return nil
                }
                return unsafe Header(rawValue: UnsafeRawPointer(header))
            }

            public static func slide(at index: Index) -> Difference? {
                guard
                    let position = number(of: index),
                    unsafe _dyld_get_image_header(position) != nil
                else {
                    return nil
                }
                return Difference(exactly: _dyld_get_image_vmaddr_slide(position))
            }

            @unsafe
            private static func path(at index: Index) -> UnsafePointer<CChar>? {
                guard let position = number(of: index) else {
                    return nil
                }
                return unsafe _dyld_get_image_name(position)
            }

            private static func number(of index: Index) -> UInt32? {
                UInt32(exactly: UInt64(index))
            }
        }

        extension Apple.Darwin.Loader.Image {

            public static func withPathBytes<R: ~Copyable>(
                at index: Index,
                _ body: (Swift::Span<CChar>) -> R
            ) -> R? {
                guard let start = unsafe path(at: index) else {
                    return nil
                }

                var length = 0
                while (unsafe start[length]) != 0 {
                    length += 1
                }

                let span = unsafe Span(_unsafeStart: start, count: length)
                return body(span)
            }

            public static func withPath<R: ~Copyable>(
                at index: Index,
                _ body: (Swift::String) -> R
            ) -> R? {
                guard let start = unsafe path(at: index) else {
                    return nil
                }

                let text = unsafe Swift::String(cString: start)
                return body(text)
            }

            public static func pathString(at index: Index) -> Swift::String? {
                withPath(at: index) { str in
                    str
                }
            }
        }

    #endif
#endif
