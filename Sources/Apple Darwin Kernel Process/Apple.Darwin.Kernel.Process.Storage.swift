#if os(macOS)
    internal import Darwin

    extension Apple.Darwin.Kernel.Process {

        public struct Storage: Sendable, Hashable {
            public var read: Cardinal

            public var written: Cardinal

            public init(read: Cardinal, written: Cardinal) {
                self.read = read
                self.written = written
            }
        }
    }

    extension Apple.Darwin.Kernel.Process.Storage {

        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Error::Error) {
            var info = rusage_info_v2()
            let result = withUnsafeMutablePointer(to: &info) { pointer in
                unsafe pointer.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { buffer in
                    unsafe proc_pid_rusage(Int32(process), RUSAGE_INFO_V2, buffer)
                }
            }
            guard result == 0 else { throw Error::Error(code: .posix(errno)) }
            self.init(
                read: Cardinal(UInt(info.ri_diskio_bytesread)),
                written: Cardinal(UInt(info.ri_diskio_byteswritten))
            )
        }
    }
#endif
