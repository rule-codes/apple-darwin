#if canImport(Darwin)

    @_spi(Syscall) public import ISO_9945
    public import Apple_Darwin
    public import Apple_Darwin_Kernel
    internal import Plist
    public import String

    extension Apple.Darwin.Metadata.Attribute {

        public func write(
            _ value: Value,
            path: borrowing Path.Borrowed,
            resolution: Apple.Darwin.Kernel.File.Attributes.Extended.Resolution = .follow
        ) throws(Apple.Darwin.Metadata.Error) {
            let bytes = Plist.Binary.serialize(Value.serialize(value))
            let name = extended.name
            let failure = bytes.withUnsafeBytes { buffer -> Apple.Darwin.Kernel.File.Attributes.Extended.Error? in
                do throws(Apple.Darwin.Kernel.File.Attributes.Extended.Error) {
                    try unsafe Apple.Darwin.Kernel.File.Attributes.Extended.set(
                        name: name,
                        value: buffer,
                        path: path,
                        resolution: resolution
                    )
                    return nil
                } catch {
                    return error
                }
            }
            if let failure {
                throw .extended(failure)
            }
        }

        public func read(
            path: borrowing Path.Borrowed,
            resolution: Apple.Darwin.Kernel.File.Attributes.Extended.Resolution = .follow
        ) throws(Apple.Darwin.Metadata.Error) -> Value {
            let bytes: [UInt8]
            do {
                bytes = try Apple.Darwin.Kernel.File.Attributes.Extended.get(
                    name: extended.name,
                    path: path,
                    resolution: resolution
                )
            } catch {
                throw .extended(error)
            }
            do {
                return try Value(plistBytes: bytes)
            } catch {
                throw .plist(error)
            }
        }

        public func remove(
            path: borrowing Path.Borrowed,
            resolution: Apple.Darwin.Kernel.File.Attributes.Extended.Resolution = .follow
        ) throws(Apple.Darwin.Metadata.Error) {
            do {
                try Apple.Darwin.Kernel.File.Attributes.Extended.remove(
                    name: extended.name,
                    path: path,
                    resolution: resolution
                )
            } catch {
                throw .extended(error)
            }
        }
    }

    extension Apple.Darwin.Metadata.Attribute {

        public func write(
            _ value: Value,
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Apple.Darwin.Metadata.Error) {
            let bytes = Plist.Binary.serialize(Value.serialize(value))
            let name = extended.name
            let failure = bytes.withUnsafeBytes { buffer -> Apple.Darwin.Kernel.File.Attributes.Extended.Error? in
                do throws(Apple.Darwin.Kernel.File.Attributes.Extended.Error) {
                    try unsafe Apple.Darwin.Kernel.File.Attributes.Extended.set(
                        name: name,
                        value: buffer,
                        descriptor
                    )
                    return nil
                } catch {
                    return error
                }
            }
            if let failure {
                throw .extended(failure)
            }
        }

        public func read(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Apple.Darwin.Metadata.Error) -> Value {
            let bytes: [UInt8]
            do {
                bytes = try Apple.Darwin.Kernel.File.Attributes.Extended.get(name: extended.name, descriptor)
            } catch {
                throw .extended(error)
            }
            do {
                return try Value(plistBytes: bytes)
            } catch {
                throw .plist(error)
            }
        }

        public func remove(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Apple.Darwin.Metadata.Error) {
            do {
                try Apple.Darwin.Kernel.File.Attributes.Extended.remove(name: extended.name, descriptor)
            } catch {
                throw .extended(error)
            }
        }
    }

#endif
