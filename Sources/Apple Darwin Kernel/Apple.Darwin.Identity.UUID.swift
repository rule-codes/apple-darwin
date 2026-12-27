#if canImport(Darwin)
    import Darwin_Kernel_Shims
    public import Apple_Darwin

    extension Apple.Darwin.Identity {

        public enum UUID {}
    }

    extension Apple.Darwin.Identity.UUID {

        public typealias Bytes = (
            UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8,
            UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8
        )

        public static func parse(_ string: Swift::String) -> Bytes? {
            var bytes: Bytes = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
            let result = string.withCString { cString in
                withUnsafeMutablePointer(to: &bytes) { pointer in
                    unsafe swift_uuid_parse(
                        cString,
                        UnsafeMutableRawPointer(pointer).assumingMemoryBound(to: UInt8.self)
                    )
                }
            }
            return result == 0 ? bytes : nil
        }

        public static let unparseLength: Int = 36

        public static func withUnparsedBytes<R: ~Copyable>(
            _ bytes: Bytes,
            case letterCase: Case = .lower,
            _ body: (Swift::Span<CChar>) -> R
        ) -> R {
            let text = characters(of: bytes, case: letterCase)
            return withUnsafePointer(to: text) { pointer in
                let start = unsafe UnsafeRawPointer(pointer).assumingMemoryBound(to: CChar.self)
                let span = unsafe Span(_unsafeStart: start, count: unparseLength)
                return body(span)
            }
        }

        public static func withUnparsed<R: ~Copyable>(
            _ bytes: Bytes,
            case letterCase: Case = .lower,
            _ body: (Swift::String) -> R
        ) -> R {
            body(unparse(bytes, case: letterCase))
        }

        public static func unparse(_ bytes: Bytes, case letterCase: Case = .lower) -> Swift::String {
            let text = characters(of: bytes, case: letterCase)
            return withUnsafePointer(to: text) { pointer in
                unsafe Swift::String(cString: UnsafeRawPointer(pointer).assumingMemoryBound(to: CChar.self))
            }
        }

        private static func characters(of bytes: Bytes, case letterCase: Case) -> InlineArray<37, CChar> {
            var text = InlineArray<37, CChar>(repeating: 0)
            withUnsafePointer(to: bytes) { input in
                withUnsafeMutablePointer(to: &text) { output in
                    let source = unsafe UnsafeRawPointer(input).assumingMemoryBound(to: UInt8.self)
                    let target = unsafe UnsafeMutableRawPointer(output).assumingMemoryBound(to: CChar.self)
                    switch letterCase {
                    case .lower: unsafe swift_uuid_unparse_lower(source, target)
                    case .upper: unsafe swift_uuid_unparse_upper(source, target)
                    }
                }
            }
            return text
        }
    }

#endif
