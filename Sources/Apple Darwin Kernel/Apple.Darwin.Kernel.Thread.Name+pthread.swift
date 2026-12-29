#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    internal import Darwin

    extension Apple.Darwin.Kernel.Thread.Name {

        public init(threadBitPattern: UInt) throws(Apple.Darwin.Kernel.Thread.Name.Error) {
            var buffer = [CChar](repeating: 0, count: Int(MAXTHREADNAMESIZE))
            let result = buffer.withUnsafeMutableBufferPointer { storage -> Int32 in
                guard let base = storage.baseAddress,
                    let thread = unsafe pthread_t(bitPattern: threadBitPattern)
                else { return EINVAL }
                return unsafe pthread_getname_np(thread, base, storage.count)
            }
            guard result == 0 else {
                throw Apple.Darwin.Kernel.Thread.Name.Error(posixErrno: result)
            }
            let bytes = buffer.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }
            try self.init(Swift::String(decoding: bytes, as: UTF8.self))
        }
    }

#endif
