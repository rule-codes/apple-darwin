#if canImport(Darwin)
    import Apple_Darwin_Kernel
    import Testing

    @Suite struct `Apple.Darwin.Kernel.Random Tests` {

        private static func filled(_ count: Int) throws -> [UInt8] {
            var bytes = [UInt8](repeating: 0, count: count)
            try bytes.withUnsafeMutableBytes { try unsafe Apple.Darwin.Kernel.Random.arc4random($0) }
            return bytes
        }

        @Test
        func `two fills of 32 bytes differ, and no room is filled with nothing`() throws {
            #expect(try Self.filled(32) != Self.filled(32))
            #expect(try Self.filled(0) == [])
        }
    }
#endif
