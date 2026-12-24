#if canImport(Darwin)
    import Apple_Darwin
    import Apple_Darwin_Kernel
    import Darwin
    import Darwin_Kernel_Shims
    import Testing

    @Suite struct `Apple.Darwin.Kernel.Port.Receive Tests` {

        private typealias Port = Apple.Darwin.Kernel.Port

        @Test
        func `a new right is held once and given back at the end of its life`() throws {
            let receive = try Port.Receive()
            let name = receive.withName { $0 }
            let send = try Port.Send(to: receive)
            #expect(name.references(MACH_PORT_RIGHT_RECEIVE) == 1)
            _ = consume receive
            #expect(name.references(MACH_PORT_RIGHT_RECEIVE) == 0)
            #expect(name.references(MACH_PORT_RIGHT_DEAD_NAME) == 1)
            _ = consume send
            #expect(name.references(MACH_PORT_RIGHT_DEAD_NAME) == nil)
        }

        @Test
        func `a right given up is not released and can be adopted`() throws {
            let name = try Port.Receive().take()
            #expect(name.references(MACH_PORT_RIGHT_RECEIVE) == 1)
            let receive = try Port.Receive(adopting: name)
            #expect(name.references(MACH_PORT_RIGHT_RECEIVE) == 1)
            _ = consume receive
            #expect(name.references(MACH_PORT_RIGHT_RECEIVE) == nil)
        }

        @Test
        func `a guarded right is given back with its context`() throws {
            let receive = try Port.Receive(context: 0x5EED)
            let context = receive.context
            #expect(context == 0x5EED)
            let name = receive.withName { $0 }
            #expect(name.references(MACH_PORT_RIGHT_RECEIVE) == 1)
            _ = consume receive
            #expect(name.references(MACH_PORT_RIGHT_RECEIVE) == nil)
        }

        @Test
        func `a guarded right given up keeps its guard`() throws {
            let name = try Port.Receive(context: 0x5EED).take()
            let guarded = mach_port_guard(swift_mach_task_self(), name.rawValue, 1, 0)
            #expect(guarded != KERN_SUCCESS)
            let receive = try Port.Receive(adopting: name, context: 0x5EED)
            _ = consume receive
            #expect(name.references(MACH_PORT_RIGHT_RECEIVE) == nil)
        }

        @Test
        func `a name that denotes nothing is an error`() {
            #expect(throws: Port.Error.invalidName) { _ = try Port.Receive(adopting: Port.Name(rawValue: 0)) }
        }
    }

#endif
