#if canImport(Darwin)
    import Cardinal
    import Darwin
    import Standard_Library_Extensions_Test_Support
    import Testing

    @_spi(Syscall) import ISO_9945
    @testable import Apple_Darwin_Kernel_Event
    import Apple_Darwin

    private typealias Kernel = Apple.Darwin.Kernel

    extension Kernel.Event.Queue.Test {

        static func closeNoThrow(_ rawDescriptor: Int32) {
            do {
                try ISO.`9945`.Kernel.Close.close(ISO.`9945`.Kernel.Descriptor(_rawValue: rawDescriptor))
            } catch {}
        }
    }

    extension Kernel.Event.Queue {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
        }
    }

    extension Kernel.Event.Queue.Test.Unit {

        @Test(.hang)
        func `create returns valid kqueue descriptor`() throws {
            let kq = try Kernel.Event.Queue.create()
            defer { Kernel.Event.Queue.Test.closeNoThrow(kq) }

            #expect(kq >= 0)
        }

        @Test
        func `Kqueue namespace exists`() {

            _ = Kernel.Event.Queue.self
        }
    }

    extension Kernel.Event.Queue.Test.Integration {

        @Test(.hang)
        func `vnode filter reports a write when a file appears in a watched directory`() throws {
            var template = Array("/tmp/vnode-XXXXXX".utf8CString)
            let made = template.withUnsafeMutableBufferPointer { buffer in
                unsafe mkdtemp(buffer.baseAddress!).map { unsafe String(cString: $0) }
            }
            let directory = try #require(made)
            defer { _ = unsafe rmdir(directory) }

            let watched = unsafe open(directory, O_EVTONLY)
            try #require(watched >= 0)
            defer { Kernel.Event.Queue.Test.closeNoThrow(watched) }

            let queue = try Kernel.Event.Queue()
            try queue.register(events: [
                Kernel.Event.Queue.Event(
                    id: Kernel.Event.ID.descriptor(watched),
                    filter: .vnode,
                    flags: .add | .clear,
                    fflags: .write | .delete | .rename
                )
            ])

            let file = directory + "/new"
            let created = unsafe open(file, O_CREAT | O_WRONLY, 0o600)
            try #require(created >= 0)
            Kernel.Event.Queue.Test.closeNoThrow(created)
            defer { _ = unsafe unlink(file) }

            var events = [Kernel.Event.Queue.Event](
                repeating: Kernel.Event.Queue.Event(id: Kernel.Event.ID(UInt(0)), filter: .read, flags: .none),
                count: 4
            )
            let count = try queue.poll(into: &events, timeout: .seconds(2))

            #expect(count == 1)
            #expect(events[0].filter == .vnode)
            #expect(events[0].id == Kernel.Event.ID.descriptor(watched))
            #expect(events[0].fflags.contains(.write))
            #expect(!events[0].fflags.contains(.delete))
        }

        @Test
        func `timer filter fires once after an interval on the continuous clock`() throws {
            let queue = try Kernel.Event.Queue()
            let id = Kernel.Event.ID(UInt(7))
            try queue.register(events: [
                Kernel.Event.Queue.Event(
                    id: id,
                    filter: .timer,
                    flags: .add | .oneshot,
                    fflags: .nanoseconds | .continuous | .critical,
                    filterData: Kernel.Event.Queue.Filter.Data(20_000_000)
                )
            ])

            var events = [Kernel.Event.Queue.Event](
                repeating: Kernel.Event.Queue.Event(id: Kernel.Event.ID(UInt(0)), filter: .read, flags: .none),
                count: 4
            )
            let count = try queue.poll(into: &events, timeout: .seconds(5))

            #expect(count == 1)
            #expect(events[0].filter == .timer)
            #expect(events[0].id == id)
            #expect(events[0].filterData >= Kernel.Event.Queue.Filter.Data(1))
            #expect(throws: Kernel.Event.Queue.Error.self) {
                try queue.register(events: [Kernel.Event.Queue.Event(id: id, filter: .timer, flags: .delete)])
            }
        }

        @Test
        func `timer filter fires at an absolute time on the continuous clock`() throws {
            let queue = try Kernel.Event.Queue()
            let id = Kernel.Event.ID(UInt(8))
            let deadline = mach_continuous_time()
            try queue.register(events: [
                Kernel.Event.Queue.Event(
                    id: id,
                    filter: .timer,
                    flags: .add | .oneshot,
                    fflags: .machTime | .absolute | .continuous,
                    filterData: Kernel.Event.Queue.Filter.Data(Int(deadline))
                )
            ])

            var events = [Kernel.Event.Queue.Event](
                repeating: Kernel.Event.Queue.Event(id: Kernel.Event.ID(UInt(0)), filter: .read, flags: .none),
                count: 4
            )
            let count = try queue.poll(into: &events, timeout: .seconds(5))

            #expect(count == 1)
            #expect(events[0].filter == .timer)
            #expect(events[0].id == id)
        }

        private static func room(_ count: Int) -> [Kernel.Event.Queue.Event] {
            Array(repeating: Kernel.Event.Queue.Event(id: Kernel.Event.ID(UInt(9)), filter: .read, flags: .none), count: count)
        }

        @Test
        func `a poll reports one wakeup however often it was sent, and then none`() throws {
            let queue = try Kernel.Event.Queue()
            let wake = try queue.wakeup()
            var events = Self.room(2)
            #expect(try queue.poll(into: &events, timeout: .zero) == 0)
            wake()
            wake()
            #expect(try queue.poll(into: &events, timeout: .zero) == 1)
            #expect(events[0].filter == .user)
            #expect(try queue.poll(into: &events, timeout: .zero) == 0)
        }

        @Test
        func `nothing to register and no room to poll into do nothing`() throws {
            let queue = try Kernel.Event.Queue()
            try queue.register(events: [])
            var none = Self.room(0)
            #expect(try queue.poll(into: &none, timeout: nil) == 0)
        }

        @Test(arguments: [Duration.seconds(Int32.max), .seconds(Int64(Int32.max) + 1), .seconds(Int64.max), .seconds(Int64.max) * 10])
        func `a poll whose timeout is longer than the kernel takes still reports what is there`(timeout: Duration) throws {
            let queue = try Kernel.Event.Queue()
            try queue.wakeup()()
            var events = Self.room(1)
            #expect(try queue.poll(into: &events, timeout: timeout) == 1)
        }

        @Test
        func `a negative timeout and an unknown descriptor are errors`() throws {
            let queue = try Kernel.Event.Queue()
            var events = Self.room(1)
            #expect(throws: Kernel.Event.Queue.Error.kevent(.EINVAL)) {
                _ = try queue.poll(into: &events, timeout: .seconds(-1))
            }
            #expect(throws: Kernel.Event.Queue.Error.kevent(.EBADF)) {
                try queue.register(events: [
                    Kernel.Event.Queue.Event(id: .descriptor(-1), filter: .read, flags: .add)
                ])
            }
        }
    }

#endif
