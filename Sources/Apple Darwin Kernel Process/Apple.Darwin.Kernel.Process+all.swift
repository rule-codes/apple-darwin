#if os(macOS)
    internal import Darwin

    extension Apple.Darwin.Kernel.Process {

        public static func all() throws(Error::Error) -> [ISO.`9945`.Kernel.Process.ID] {
            let expected = unsafe proc_listallpids(nil, 0)
            guard expected > 0 else { throw Error::Error(code: .posix(errno)) }
            var processes = [pid_t](repeating: 0, count: Int(expected) + 64)
            let size = Int32(processes.count * MemoryLayout<pid_t>.stride)
            let filled = processes.withUnsafeMutableBytes { unsafe proc_listallpids($0.baseAddress, size) }
            guard filled > 0 else { throw Error::Error(code: .posix(errno)) }
            return processes.prefix(Int(filled)).map { ISO.`9945`.Kernel.Process.ID($0) }
        }
    }
#endif
