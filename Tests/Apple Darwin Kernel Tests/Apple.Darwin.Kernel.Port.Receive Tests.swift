#if canImport(Darwin)
    import Apple_Darwin
    import Apple_Darwin_Kernel
    import Darwin
    import Darwin_Kernel_Shims
    import Standard_Library_Extensions_Test_Support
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

        @Test
        func `an unchecked right is taken over and given back`() throws {
            let name = try Port.Receive().take()
            _ = Port.Receive(unchecked: name)
            #expect(name.references(MACH_PORT_RIGHT_RECEIVE) == nil)
        }

        @Test
        func `a borrowed right is not given back`() throws {
            let name = try Port.Receive().take()
            let borrowed = Port.Receive.borrow(name) { right in right.withName { $0 } }
            #expect(borrowed == name)
            #expect(name.references(MACH_PORT_RIGHT_RECEIVE) == 1)
            _ = Port.Receive(unchecked: name)
        }

        @Test
        func `a guard is put on a right and taken off`() throws {
            var receive = try Port.Receive()
            let name = receive.withName { $0 }
            try receive.addGuard(context: 0x5EED)
            let guarded = receive.context
            #expect(guarded == 0x5EED)
            try receive.removeGuard()
            let removed = receive.context
            #expect(removed == nil)
            _ = consume receive
            #expect(name.references(MACH_PORT_RIGHT_RECEIVE) == nil)
        }

        @Test
        func `the make-send count counts the send rights made and can be set`() throws {
            let receive = try Port.Receive()
            let start = try receive.makeSendCount()
            #expect(start == 0)
            let send = try Port.Send(to: receive)
            let once = try Port.Send.Once(to: receive)
            let made = try receive.makeSendCount()
            #expect(made == 1)
            try receive.setMakeSendCount(7)
            let set = try receive.makeSendCount()
            #expect(set == 7)
            _ = consume send
            _ = consume once
            _ = consume receive
        }

        @Test
        func `a right is adopted only with a context where it is guarded, and without one where it is not`() throws {
            let invalid = Port.Error.kernel(code: KERN_INVALID_ARGUMENT)
            let guarded = try Port.Receive(context: 0x5EED).take()
            #expect(throws: invalid) { _ = try Port.Receive(adopting: guarded) }
            _ = try Port.Receive(adopting: guarded, context: 0x5EED)
            let plain = try Port.Receive().take()
            #expect(throws: invalid) { _ = try Port.Receive(adopting: plain, context: 0x5EED) }
            _ = try Port.Receive(adopting: plain)
            #expect(plain.references(MACH_PORT_RIGHT_RECEIVE) == nil)
        }

        @Test
        func `a guard that is not there cannot be taken off`() throws {
            var receive = try Port.Receive()
            var failure: Port.Error?
            do throws(Port.Error) {
                try receive.removeGuard()
            } catch {
                failure = error
            }
            #expect(failure == .kernel(code: KERN_INVALID_ARGUMENT))
        }

        #if os(macOS)
            @Test(.hang)
            func `a right given back twice ends the process`() async {
                await #expect(processExitsWith: .failure) {
                    let name = try Apple.Darwin.Kernel.Port.Receive().take()
                    _ = Apple.Darwin.Kernel.Port.Receive(unchecked: name)
                    _ = Apple.Darwin.Kernel.Port.Receive(unchecked: name)
                }
            }
        #endif
    }

#endif
