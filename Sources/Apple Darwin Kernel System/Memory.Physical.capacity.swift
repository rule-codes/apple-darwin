#if canImport(Darwin)

    public import Memory
    internal import Apple_Darwin_Kernel

    extension Memory.Physical {

        public static var capacity: Memory.Capacity {
            let bytes: UInt
            do throws(Apple.Darwin.Kernel.Sysctl.Error) {
                bytes = try Apple.Darwin.Kernel.Sysctl.byName("hw.memsize", as: UInt.self)
            } catch {
                bytes = 0
            }
            return Memory.Capacity(_unchecked: Cardinal(bytes))
        }
    }

#endif
