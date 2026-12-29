#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    internal import Darwin

    extension Apple.Darwin.Kernel.Thread {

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
    extension Apple.Darwin.Kernel.Thread.Current: Sendable {}

    extension Apple.Darwin.Kernel.Thread.Current {

        public func name() throws(Apple.Darwin.Kernel.Thread.Name.Error) -> Apple.Darwin.Kernel.Thread.Name {
            var buffer = [CChar](repeating: 0, count: Int(MAXTHREADNAMESIZE))
            let result = buffer.withUnsafeMutableBufferPointer { storage -> Int32 in
                guard let base = storage.baseAddress else { return EINVAL }
                return unsafe pthread_getname_np(pthread_self(), base, storage.count)
            }
            guard result == 0 else {
                throw Apple.Darwin.Kernel.Thread.Name.Error(posixErrno: result)
            }
            let bytes = buffer.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }
            return try Apple.Darwin.Kernel.Thread.Name(Swift::String(decoding: bytes, as: UTF8.self))
        }

        public func set(qos: Apple.Darwin.Kernel.Thread.QoS) {
            guard let qosClass = qos.qosClass else { return }
            _ = pthread_set_qos_class_self_np(qosClass, 0)
        }

        public func set(name: Apple.Darwin.Kernel.Thread.Name) throws(Apple.Darwin.Kernel.Thread.Name.Error) {
            let result = unsafe name.withCString { unsafe pthread_setname_np($0) }
            guard result == 0 else {
                throw Apple.Darwin.Kernel.Thread.Name.Error(posixErrno: result == -1 ? errno : result)
            }
        }
    }

#endif
