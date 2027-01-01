#if canImport(Darwin)
    import Apple_Darwin
    import Apple_Darwin_Kernel
    import Darwin
    import Darwin_Kernel_Shims
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite struct `Apple.Darwin.Kernel.Port.Send.Once Tests` {

        private typealias Port = Apple.Darwin.Kernel.Port

        @Test
        func `a right has a name of its own and is given back once`() throws {
            let receive = try Port.Receive()
            let once = try Port.Send.Once(to: receive)
            let origin = receive.withName { $0 }
            let name = once.withName { $0 }
            #expect(name != origin)
            #expect(name.references(MACH_PORT_RIGHT_SEND_ONCE) == 1)
            _ = consume once
            #expect(name.references(MACH_PORT_RIGHT_SEND_ONCE) == nil)
            _ = consume receive
        }

        @Test
        func `a right given up is not released and can be adopted`() throws {
            let receive = try Port.Receive()
            let name = try Port.Send.Once(to: receive).take()
            #expect(name.references(MACH_PORT_RIGHT_SEND_ONCE) == 1)
            let once = try Port.Send.Once(adopting: name)
            #expect(name.references(MACH_PORT_RIGHT_SEND_ONCE) == 1)
            _ = consume once
            #expect(name.references(MACH_PORT_RIGHT_SEND_ONCE) == nil)
            _ = consume receive
        }

        #if os(macOS)
            @Test(.hang)
            func `a right given back twice ends the process`() async {
                await #expect(processExitsWith: .failure) {
                    let receive = try Apple.Darwin.Kernel.Port.Receive()
                    let name = try Apple.Darwin.Kernel.Port.Send.Once(to: receive).take()
                    _ = Apple.Darwin.Kernel.Port.Send.Once(unchecked: name)
                    _ = Apple.Darwin.Kernel.Port.Send.Once(unchecked: name)
                }
            }
        #endif
    }

#endif
