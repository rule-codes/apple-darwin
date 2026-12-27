#if os(macOS)
    internal import Darwin

    extension Apple.Darwin.Kernel.Process {

        public struct File: Sendable, Hashable {
            public var path: Path::Path

            public var lock: Lock

            public init(path: Path::Path, lock: Lock) {
                self.path = path
                self.lock = lock
            }
        }
    }

    extension Apple.Darwin.Kernel.Process.File {

        public static func all(openedBy process: ISO.`9945`.Kernel.Process.ID) throws(Error::Error) -> [Self] {
            let id = Int32(process)
            let room = unsafe proc_pidinfo(id, PROC_PIDLISTFDS, 0, nil, 0)
            guard room > 0 else { throw Error::Error(code: .posix(errno)) }
            let stride = MemoryLayout<proc_fdinfo>.stride
            var descriptors = [proc_fdinfo](repeating: proc_fdinfo(), count: Int(room) / stride)
            let used = descriptors.withUnsafeMutableBytes {
                unsafe proc_pidinfo(id, PROC_PIDLISTFDS, 0, $0.baseAddress, Int32($0.count))
            }
            guard used > 0 else { throw Error::Error(code: .posix(errno)) }
            let hasLock: UInt32 = 0x4000
            return descriptors.prefix(Int(used) / stride).compactMap { descriptor in
                guard descriptor.proc_fdtype == UInt32(PROX_FDTYPE_VNODE) else { return nil }
                var info = vnode_fdinfowithpath()
                let wanted = Int32(MemoryLayout<vnode_fdinfowithpath>.size)
                guard unsafe proc_pidfdinfo(id, descriptor.proc_fd, PROC_PIDFDVNODEPATHINFO, &info, wanted) == wanted,
                    let path = Apple.Darwin.Kernel.Process.path(of: info.pvip)
                else { return nil }
                return Self(path: path, lock: info.pfi.fi_openflags & hasLock != 0 ? .held : .unheld)
            }
        }
    }
#endif
