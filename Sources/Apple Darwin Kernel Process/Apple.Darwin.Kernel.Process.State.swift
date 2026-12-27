#if os(macOS)
    internal import Darwin

    extension Apple.Darwin.Kernel.Process {

        public enum State: Sendable, Hashable {
            case starting

            case running

            case sleeping

            case stopped

            case zombie
        }
    }

    extension Apple.Darwin.Kernel.Process.State {

        init?(status: UInt32) {
            switch Int32(status) {
            case SIDL: self = .starting
            case SRUN: self = .running
            case SSLEEP: self = .sleeping
            case SSTOP: self = .stopped
            case SZOMB: self = .zombie
            default: return nil
            }
        }
    }
#endif
