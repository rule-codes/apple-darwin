#if os(macOS)
    internal import Darwin

    extension Apple.Darwin.Kernel.Process {

        public struct Arguments: Sendable, Hashable {
            public var values: [Swift.String]

            public var environment: [Swift.String]

            public init(values: [Swift.String], environment: [Swift.String]) {
                self.values = values
                self.environment = environment
            }
        }
    }

    extension Apple.Darwin.Kernel.Process.Arguments {

        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Error::Error) {
            var name: [Int32] = [CTL_KERN, KERN_PROCARGS2, Int32(process)]
            var size = 0
            guard unsafe sysctl(&name, 3, nil, &size, nil, 0) == 0, size > 0 else {
                throw Error::Error(code: .posix(errno))
            }
            var bytes = [UInt8](repeating: 0, count: size)
            let result = bytes.withUnsafeMutableBytes { unsafe sysctl(&name, 3, $0.baseAddress, &size, nil, 0) }
            guard result == 0 else { throw Error::Error(code: .posix(errno)) }
            guard let arguments = Self(procargs: [UInt8](bytes.prefix(size))) else {
                throw Error::Error(code: .posix(EINVAL))
            }
            self = arguments
        }

        public init?(procargs bytes: [UInt8]) {
            guard bytes.count >= 4 else { return nil }
            let count = bytes.prefix(4).reversed().reduce(0) { $0 << 8 | Int($1) }
            guard count <= bytes.count else { return nil }
            var index = 4
            while index < bytes.count, bytes[index] != 0 { index += 1 }
            while index < bytes.count, bytes[index] == 0 { index += 1 }
            var strings: [Swift.String] = []
            var environment: [Swift.String] = []
            while index < bytes.count {
                let end = bytes[index...].firstIndex(of: 0) ?? bytes.endIndex
                if strings.count < count {
                    strings.append(Swift.String(decoding: bytes[index..<end], as: UTF8.self))
                } else {
                    guard end > index else { break }
                    environment.append(Swift.String(decoding: bytes[index..<end], as: UTF8.self))
                }
                index = end + 1
            }
            guard strings.count == count else { return nil }
            self.init(values: strings, environment: environment)
        }
    }
#endif
