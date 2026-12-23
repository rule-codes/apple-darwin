#if os(macOS)
    internal import Darwin

    extension Apple.Darwin.Kernel.Process {

        public struct Task: Sendable, Hashable {
            public var resident: Cardinal

            public var virtual: Cardinal

            public var threads: Cardinal

            public init(resident: Cardinal, virtual: Cardinal, threads: Cardinal) {
                self.resident = resident
                self.virtual = virtual
                self.threads = threads
            }
        }
    }

    extension Apple.Darwin.Kernel.Process.Task {

        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Error::Error) {
            var info = proc_taskinfo()
            let size = Int32(MemoryLayout<proc_taskinfo>.size)
            guard unsafe proc_pidinfo(Int32(process), PROC_PIDTASKINFO, 0, &info, size) == size else {
                throw Error::Error(code: .posix(errno))
            }
            self.init(
                resident: Cardinal(UInt(info.pti_resident_size)),
                virtual: Cardinal(UInt(info.pti_virtual_size)),
                threads: Cardinal(UInt(info.pti_threadnum))
            )
        }
    }
#endif
