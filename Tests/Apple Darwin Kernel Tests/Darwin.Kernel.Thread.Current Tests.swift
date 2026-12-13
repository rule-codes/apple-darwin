#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    import Testing

    @testable import Apple_Darwin_Kernel

    extension Darwin.Kernel.Thread.Current {
        @Suite
        struct Test {
            @Suite struct Unit {}
        }
    }

    extension Darwin.Kernel.Thread.Current.Test.Unit {
        @Test
        func `naming the calling thread reads back the same name`() throws {
            try Darwin.Kernel.Thread.current { thread throws(Darwin.Kernel.Thread.Name.Error) in
                let before = try thread.name()
                let name = try Darwin.Kernel.Thread.Name("rule.codes test thread")
                try thread.set(name: name)
                let after = try thread.name()
                try thread.set(name: before)
                #expect(after == name)
            }
        }

        @Test
        func `a name of the full limit reads back whole`() throws {
            try Darwin.Kernel.Thread.current { thread throws(Darwin.Kernel.Thread.Name.Error) in
                let before = try thread.name()
                let name = try Darwin.Kernel.Thread.Name(
                    Swift.String(repeating: "n", count: Darwin.Kernel.Thread.Name.limit)
                )
                try thread.set(name: name)
                let after = try thread.name()
                try thread.set(name: before)
                #expect(after == name)
            }
        }
    }
#endif
