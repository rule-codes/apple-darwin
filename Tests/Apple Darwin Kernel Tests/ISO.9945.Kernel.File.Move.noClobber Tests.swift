#if os(macOS)
    import Apple_Darwin_Kernel
    import ISO_9945
    import Path
    import Testing

    @Suite struct `ISO.9945.Kernel.File.Move.noClobber Tests` {

        private typealias Move = ISO.`9945`.Kernel.File.Move

        @Test
        func `a file is moved only to a name that is free`() throws {
            try Folder.with { folder in
                try folder.write("one", to: "one")
                try folder.write("two", to: "two")
                let one = try folder.path("one")
                let two = try folder.path("two")
                let three = try folder.path("three")

                #expect(throws: ISO.`9945`.Kernel.File.Rename.Error.exists) {
                    try Move.noClobber(from: one.view, to: two.view)
                }
                #expect(try folder.read("two") == "two")

                try Move.noClobber(from: one.view, to: three.view)
                #expect(try folder.read("three") == "one")
            }
        }

        @Test
        func `two files change places`() throws {
            try Folder.with { folder in
                try folder.write("one", to: "one")
                try folder.write("two", to: "two")
                let one = try folder.path("one")
                let two = try folder.path("two")

                try Move.exchange(one.view, two.view)

                #expect(try folder.read("one") == "two")
                #expect(try folder.read("two") == "one")
            }
        }
    }
#endif
