#if canImport(Darwin)

    public import Memory
    internal import Apple_Darwin_Kernel

    extension Memory.Physical {

        public static var capacity: Memory.Capacity {
            let value: UInt64
            do throws(Apple.Darwin.Kernel.Sysctl.Error) {
                value = try Apple.Darwin.Kernel.Sysctl.byName("hw.memsize", as: UInt64.self)
            } catch {
                value = 0
            }
            guard let bytes = UInt(exactly: value) else {
                preconditionFailure("hw.memsize is not representable as UInt")
            }
            return Memory.Capacity(_unchecked: Cardinal(bytes))
        }
    }

#endif
