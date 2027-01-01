#if canImport(Darwin)
    import Apple_Darwin
    import Apple_Darwin_Kernel
    import Darwin
    import Darwin_Kernel_Shims
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite struct `Apple.Darwin.Kernel.Port.Send Tests` {

        private typealias Port = Apple.Darwin.Kernel.Port

        @Test
        func `each right made or copied is one reference`() throws {
            let receive = try Port.Receive()
            let name = receive.withName { $0 }
            #expect(name.references(MACH_PORT_RIGHT_SEND) == 0)
            let made = try Port.Send(to: receive)
            #expect(name.references(MACH_PORT_RIGHT_SEND) == 1)
            let copy = try made.copy()
            #expect(name.references(MACH_PORT_RIGHT_SEND) == 2)
            _ = consume made
            #expect(name.references(MACH_PORT_RIGHT_SEND) == 1)
            _ = consume copy
            #expect(name.references(MACH_PORT_RIGHT_SEND) == 0)
            _ = consume receive
        }

        @Test
        func `a right given up is not released and can be adopted`() throws {
            let receive = try Port.Receive()
            let name = try Port.Send(to: receive).take()
            #expect(name.references(MACH_PORT_RIGHT_SEND) == 1)
            let send = try Port.Send(adopting: name)
            #expect(name.references(MACH_PORT_RIGHT_SEND) == 1)
            _ = consume send
            #expect(name.references(MACH_PORT_RIGHT_SEND) == 0)
            _ = consume receive
        }

        @Test
        func `a right whose receiver is gone cannot be copied or adopted`() throws {
            let receive = try Port.Receive()
            let send = try Port.Send(to: receive)
            _ = consume receive
            var failure: Port.Error?
            do throws(Port.Error) {
                _ = try send.copy()
            } catch {
                failure = error
            }
            #expect(failure == .deadName)
            let name = send.take()
            #expect(name.references(MACH_PORT_RIGHT_DEAD_NAME) == 1)
            #expect(throws: Port.Error.deadName) { _ = try Port.Send(adopting: name) }
            let released = mach_port_deallocate(swift_mach_task_self(), name.rawValue)
            #expect(released == KERN_SUCCESS)
        }

        @Test
        func `the name of a dead port is a dead name`() {
            #expect(throws: Port.Error.deadName) { _ = try Port.Send(adopting: Port.Name(rawValue: .max)) }
        }

        @Test
        func `a name of another kind of right is an error`() throws {
            let receive = try Port.Receive()
            let name = receive.withName { $0 }
            #expect(throws: Port.Error.invalidRight) { _ = try Port.Send(adopting: name) }
            _ = consume receive
        }

        @Test
        func `a borrowed right is not given back`() throws {
            let receive = try Port.Receive()
            let name = try Port.Send(to: receive).take()
            let copy = try Port.Send.borrow(name) { send throws(Port.Error) in try send.copy().take() }
            #expect(copy == name)
            #expect(name.references(MACH_PORT_RIGHT_SEND) == 2)
            _ = Port.Send(unchecked: name)
            _ = Port.Send(unchecked: copy)
            #expect(name.references(MACH_PORT_RIGHT_SEND) == 0)
            _ = consume receive
        }

        @Test
        func `a dead port cannot be copied`() {
            let send = Port.Send(unchecked: Port.Name(rawValue: .max))
            var failure: Port.Error?
            do throws(Port.Error) {
                _ = try send.copy()
            } catch {
                failure = error
            }
            #expect(failure == .deadName)
        }

        #if os(macOS)
            @Test(.hang)
            func `a right given back twice ends the process`() async {
                await #expect(processExitsWith: .failure) {
                    let receive = try Apple.Darwin.Kernel.Port.Receive()
                    let name = try Apple.Darwin.Kernel.Port.Send(to: receive).take()
                    _ = consume receive
                    _ = Apple.Darwin.Kernel.Port.Send(unchecked: name)
                    _ = Apple.Darwin.Kernel.Port.Send(unchecked: name)
                }
            }
        #endif
    }

#endif
