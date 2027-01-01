#if canImport(Darwin)
    import Darwin
    import Standard_Library_Extensions_Test_Support
    import Testing

    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_File
    @testable import Apple_Darwin_Kernel_Event
    import Apple_Darwin

    private typealias Kernel = Apple.Darwin.Kernel

    extension Kernel.Event.Queue.Event {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Kernel.Event.Queue.Event.Test.Unit {

        @Test(.hang)
        func `event roundtrips through C conversion`() throws {

            let pipe = try ISO.`9945`.Kernel.Pipe.pipe()

            let original = Kernel.Event.Queue.Event(
                id: Kernel.Event.ID.descriptor(pipe.read._rawValue),
                filter: .read,
                flags: .add | .enable,
                fflags: .none,
                filterData: .zero,
                data: Kernel.Event.Queue.Event.Data(42)
            )

            let cEvent = unsafe original.cValue
            let restored = unsafe Kernel.Event.Queue.Event(cEvent)

            #expect(restored.id == original.id)
            #expect(restored.filter == original.filter)
            #expect(restored.flags == original.flags)
            #expect(restored.fflags == original.fflags)

        }

        @Test
        func `event data roundtrips value`() {
            let data = Kernel.Event.Queue.Event.Data(12345)
            #expect(data == 12345)
        }

        @Test
        func `event data zero constant exists`() {
            let data = Kernel.Event.Queue.Event.Data.zero
            #expect(data == 0)
        }

        @Test
        func `event conforms to Equatable`() {
            let event1 = Kernel.Event.Queue.Event(
                id: Kernel.Event.ID(UInt(42)),
                filter: .read,
                flags: .add
            )
            let event2 = Kernel.Event.Queue.Event(
                id: Kernel.Event.ID(UInt(42)),
                filter: .read,
                flags: .add
            )
            let event3 = Kernel.Event.Queue.Event(
                id: Kernel.Event.ID(UInt(42)),
                filter: .write,
                flags: .add
            )

            #expect(event1 == event2)
            #expect(event1 != event3)
        }

        @Test
        func `event conforms to Hashable`() {
            let event1 = Kernel.Event.Queue.Event(
                id: Kernel.Event.ID(UInt(42)),
                filter: .read,
                flags: .add
            )
            let event2 = Kernel.Event.Queue.Event(
                id: Kernel.Event.ID(UInt(42)),
                filter: .read,
                flags: .add
            )

            #expect(event1.hashValue == event2.hashValue)
        }
    }

#endif
