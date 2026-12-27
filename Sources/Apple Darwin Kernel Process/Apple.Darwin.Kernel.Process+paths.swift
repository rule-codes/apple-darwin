#if os(macOS)
    internal import Darwin

    extension Apple.Darwin.Kernel.Process {

        public static func executable(of process: ISO.`9945`.Kernel.Process.ID) throws(Error::Error) -> Path::Path {
            var buffer = [UInt8](repeating: 0, count: 4 * Int(MAXPATHLEN))
            let length = buffer.withUnsafeMutableBytes {
                unsafe proc_pidpath(Int32(process), $0.baseAddress, UInt32($0.count))
            }
            guard length > 0 else { throw Error::Error(code: .posix(errno)) }
            let units = [UInt8](buffer.prefix(Int(length)))
            return Path::Path(units.span)
        }

        public static func directory(of process: ISO.`9945`.Kernel.Process.ID) throws(Error::Error) -> Path::Path {
            var info = proc_vnodepathinfo()
            let size = Int32(MemoryLayout<proc_vnodepathinfo>.size)
            guard unsafe proc_pidinfo(Int32(process), PROC_PIDVNODEPATHINFO, 0, &info, size) == size else {
                throw Error::Error(code: .posix(errno))
            }
            guard let directory = path(of: info.pvi_cdir) else { throw Error::Error(code: .posix(ENOENT)) }
            return directory
        }

        static func path(of vnode: vnode_info_path) -> Path::Path? {
            let units = withUnsafeBytes(of: vnode.vip_path) { bytes in
                unsafe [UInt8](bytes.prefix { $0 != 0 })
            }
            guard !units.isEmpty else { return nil }
            return Path::Path(units.span)
        }
    }
#endif
