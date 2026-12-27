#if os(macOS)
    extension Apple.Darwin.Kernel.Process.File {

        public enum Lock: Sendable, Hashable {
            case held

            case unheld
        }
    }
#endif
