#if os(macOS)

    import Apple_Darwin_Kernel
    import ISO_9945
    import ISO_9945_Kernel_Socket
    import Testing

    extension Apple.Darwin.Kernel.Socket.Virtual.Address {
        @Suite struct Test {}
    }

    extension Apple.Darwin.Kernel.Socket.Virtual.Address.Test {
        typealias Address = Apple.Darwin.Kernel.Socket.Virtual.Address

        @Test func `an address is read back from its storage`() {
            let address = Address(context: .host, port: .init(rawValue: 1234))
            #expect(address.storage.family == .virtual)
            #expect(Address(address.storage) == address)
        }

        @Test func `the storage of another family is no address`() {
            #expect(Address(ISO.`9945`.Kernel.Socket.Address.IPv4.loopback(port: 1).storage) == nil)
        }
    }

#endif
