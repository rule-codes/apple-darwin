#if canImport(Darwin)

    public import ISO_9945

    extension ISO.`9945`.Kernel.File.Flush {

        @inlinable
        public static func data(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Self.Error) {
            while true {
                do throws(Self.Error) {
                    try Self.barrierFsync(descriptor)
                    return
                } catch  where error.code.isInterrupted {
                    continue
                }
            }
        }
    }

    extension ISO.`9945`.Kernel.File.Flush {

        @inlinable
        public static func full(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Self.Error) {
            while true {
                do throws(Self.Error) {
                    try Self.fullFsync(descriptor)
                    return
                } catch  where error.code.isInterrupted {
                    continue
                }
            }
        }
    }

    extension ISO.`9945`.Kernel.File.Flush {

        @inlinable
        public static func barrier(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Self.Error) {
            while true {
                do throws(Self.Error) {
                    try Self.barrierFsync(descriptor)
                    return
                } catch  where error.code.isInterrupted {
                    continue
                }
            }
        }
    }

#endif
