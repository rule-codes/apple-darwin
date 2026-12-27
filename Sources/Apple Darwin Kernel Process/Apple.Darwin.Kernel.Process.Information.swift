#if os(macOS)
    internal import Darwin

    extension Apple.Darwin.Kernel.Process {

        public struct Information: Sendable {
            public var parent: ISO.`9945`.Kernel.Process.ID

            public var user: ISO.`9945`.Kernel.User.ID

            public var state: State

            public var started: Time::Time.Instant

            public init(
                parent: ISO.`9945`.Kernel.Process.ID,
                user: ISO.`9945`.Kernel.User.ID,
                state: State,
                started: Time::Time.Instant
            ) {
                self.parent = parent
                self.user = user
                self.state = state
                self.started = started
            }
        }
    }

    extension Apple.Darwin.Kernel.Process.Information {

        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Error::Error) {
            var info = proc_bsdinfo()
            let size = Int32(MemoryLayout<proc_bsdinfo>.size)
            guard unsafe proc_pidinfo(Int32(process), PROC_PIDTBSDINFO, 0, &info, size) == size else {
                throw Error::Error(code: .posix(errno))
            }
            guard let state = Apple.Darwin.Kernel.Process.State(status: info.pbi_status) else {
                throw Error::Error(code: .posix(EINVAL))
            }
            self.init(
                parent: ISO.`9945`.Kernel.Process.ID(Int32(bitPattern: info.pbi_ppid)),
                user: ISO.`9945`.Kernel.User.ID(info.pbi_uid),
                state: state,
                started: Time::Time.Instant(
                    _unchecked: (),
                    secondsSinceUnixEpoch: Int64(info.pbi_start_tvsec),
                    nanosecondFraction: Int32(info.pbi_start_tvusec) * 1_000
                )
            )
        }
    }
#endif
