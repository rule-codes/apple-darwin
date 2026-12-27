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

            private static func number(of index: Index) -> UInt32? {
                UInt32(exactly: UInt(bitPattern: Int(bitPattern: index)))
            }

            public static func header(at index: Index) -> Header? {
                guard
                    let number = number(of: index),
                    let header = unsafe _dyld_get_image_header(number)
                else {
                    return nil
                }
                return unsafe Header(rawValue: UnsafeRawPointer(header))
            }

            public static func slide(at index: Index) -> Difference {
                guard let number = number(of: index) else { return .zero }
                return Difference(exactly: _dyld_get_image_vmaddr_slide(number))
            }

            @unsafe
            internal static func path(at index: Index) -> UnsafePointer<CChar>? {
                guard let number = number(of: index) else { return nil }
                return unsafe _dyld_get_image_name(number)
            }
        }

        extension Apple.Darwin.Loader.Image {

            public static func withPathBytes<R: ~Copyable>(
                at index: Index,
                _ body: (Swift::Span<CChar>) -> R
            ) -> R? {
                guard
                    let ptr = unsafe path(at: index)
                else {
                    return nil
                }

                var length = 0
                while (unsafe ptr[length]) != 0 {
                    length += 1
                }

                let span = unsafe Span(_unsafeStart: ptr, count: length)
                return body(span)
            }

            public static func withPath<R: ~Copyable>(
                at index: Index,
                _ body: (Swift::String) -> R
            ) -> R? {
                guard
                    let ptr = unsafe path(at: index)
                else {
                    return nil
                }

                let str = unsafe Swift::String(cString: ptr)
                return body(str)
            }

            public static func pathString(at index: Index) -> Swift::String? {
                withPath(at: index) { str in
                    str
                }
            }
        }

    #endif
#endif
