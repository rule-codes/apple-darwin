#if canImport(Darwin)
    public import Standard_Library_Extensions_Span

    public import Random
    internal import Darwin

    extension Darwin.Kernel {

        public enum Random: Sendable {}
    }

    extension Darwin.Kernel.Random {

        public static func arc4random(_ span: inout Span<UInt8>.Mutable) throws(Random.Error) {
            try span.withUnsafeMutableBytes {
                (buffer: UnsafeMutableRawBufferPointer) throws(Random.Error) in

                try unsafe Self.arc4random(buffer)
            }
        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: arc4random_buf takes a raw pointer and a count; this overload is the C boundary the Span overload calls.
        public static func arc4random(_ buffer: UnsafeMutableRawBufferPointer) throws(Random.Error) {
            guard let base = buffer.baseAddress, buffer.count > 0 else { return }
            unsafe arc4random_buf(base, buffer.count)
        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: arc4random_buf takes a raw pointer and a count; this overload is the C boundary the Span overload calls.
        public static func arc4random(
            _ buffer: UnsafeMutableBufferPointer<UInt8>
        ) throws(Random.Error) {

            try unsafe Self.arc4random(UnsafeMutableRawBufferPointer(buffer))
        }
    }

#endif
