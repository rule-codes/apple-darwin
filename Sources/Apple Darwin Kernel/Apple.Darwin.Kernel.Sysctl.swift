#if canImport(Darwin)

    public import Apple_Darwin
    internal import Error
    internal import Darwin

    extension Apple.Darwin.Kernel {

        public enum Sysctl {}
    }

    extension Apple.Darwin.Kernel.Sysctl {

        public static func byName<T: FixedWidthInteger>(
            _ name: Swift::String,
            as type: T.Type = T.self
        ) throws(Error) -> T {
            var value = T(0)
            var size = MemoryLayout<T>.size

            let result = name.withCString { cName in
                unsafe sysctlbyname(cName, &value, &size, nil, 0)
            }
            guard result == 0 else {
                throw .current()
            }
            return value
        }
    }

#endif
