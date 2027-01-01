#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    import Darwin
    import Foundation
    import Standard_Library_Extensions_Test_Support
    import Testing

    @testable import Apple_Darwin_Kernel

    extension Apple.Darwin.Kernel.Thread.Current {
        @Suite
        struct Test {
            @Suite struct Unit {}
        }
    }

    extension Apple.Darwin.Kernel.Thread.Current.Test.Unit {
        @Test(.hang)
        func `a set quality of service is the calling thread's`() async {
            let read = await withCheckedContinuation { (done: CheckedContinuation<UInt32, Never>) in
                Foundation.Thread.detachNewThread {
                    Apple.Darwin.Kernel.Thread.current { thread in thread.set(qos: .utility) }
                    done.resume(returning: qos_class_self().rawValue)
                }
            }
            #expect(read == QOS_CLASS_UTILITY.rawValue)
        }

        @Test
        func `naming the calling thread reads back the same name`() throws {
            try Apple.Darwin.Kernel.Thread.current { thread throws(Apple.Darwin.Kernel.Thread.Name.Error) in
                let before = try thread.name()
                let name = try Apple.Darwin.Kernel.Thread.Name("rule.codes test thread")
                try thread.set(name: name)
                let after = try thread.name()
                try thread.set(name: before)
                #expect(after == name)
            }
        }

        @Test
        func `a name of the full limit reads back whole`() throws {
            try Apple.Darwin.Kernel.Thread.current { thread throws(Apple.Darwin.Kernel.Thread.Name.Error) in
                let before = try thread.name()
                let name = try Apple.Darwin.Kernel.Thread.Name(
                    Swift.String(repeating: "n", count: Apple.Darwin.Kernel.Thread.Name.limit)
                )
                try thread.set(name: name)
                let after = try thread.name()
                try thread.set(name: before)
                #expect(after == name)
            }
        }
    }
#endif
