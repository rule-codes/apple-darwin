#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    public import Cardinal
    import Apple_Darwin_Memory_Shims

    extension Apple.Darwin.Memory.Allocation {

        public struct Statistics: Sendable, Equatable {

            public let blocksInUse: Cardinal

            public let bytesInUse: Cardinal

            public init(blocksInUse: Cardinal = .zero, bytesInUse: Cardinal = .zero) {
                self.blocksInUse = blocksInUse
                self.bytesInUse = bytesInUse
            }
        }
    }

    extension Apple.Darwin.Memory.Allocation.Statistics {

        public static func capture() -> Self {
            var stats = malloc_statistics_t()
            unsafe darwin_malloc_zone_statistics(&stats)

            return Self(
                blocksInUse: Cardinal(UInt(stats.blocks_in_use)),
                bytesInUse: Cardinal(UInt(stats.size_in_use))
            )
        }
    }

#endif
