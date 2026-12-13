#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    internal import Darwin

    extension Apple_Darwin::Darwin.Kernel.Thread {

        public struct Current: ~Copyable {
        }

        public static func current<Result: ~Copyable, Failure: Swift::Error>(
            _ body: (borrowing Current) throws(Failure) -> Result
        ) throws(Failure) -> Result {
            let thread = Current()
            return try body(thread)
        }
    }

    @available(*, unavailable)
    extension Apple_Darwin::Darwin.Kernel.Thread.Current: Sendable {}

    extension Apple_Darwin::Darwin.Kernel.Thread.Current {

        public func name() throws(Apple_Darwin::Darwin.Kernel.Thread.Name.Error) -> Apple_Darwin::Darwin.Kernel.Thread.Name {
            var buffer = [CChar](repeating: 0, count: Int(MAXTHREADNAMESIZE))
            let result = unsafe buffer.withUnsafeMutableBufferPointer { storage -> Int32 in
                guard let base = storage.baseAddress else { return EINVAL }
                return unsafe pthread_getname_np(pthread_self(), base, storage.count)
            }
            guard result == 0 else {
                throw Apple_Darwin::Darwin.Kernel.Thread.Name.Error(posixErrno: result)
            }
            let bytes = buffer.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }
            return try Apple_Darwin::Darwin.Kernel.Thread.Name(Swift::String(decoding: bytes, as: UTF8.self))
        }

        public func set(name: Apple_Darwin::Darwin.Kernel.Thread.Name) throws(Apple_Darwin::Darwin.Kernel.Thread.Name.Error) {
            let result = unsafe name.withCString { unsafe pthread_setname_np($0) }
            guard result == 0 else {
                throw Apple_Darwin::Darwin.Kernel.Thread.Name.Error(posixErrno: result == -1 ? errno : result)
            }
        }
    }

#endif
