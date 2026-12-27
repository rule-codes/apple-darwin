#if Loader && os(macOS)
    import Apple_Darwin_Loader
    import Darwin
    import Loader
    import Testing

    @Suite struct `Loader.Symbol+Darwin Tests` {

        @Test
        func `a symbol of the C library is found where dlsym finds it`() throws {
            let handle = unsafe dlopen(nil, RTLD_NOW)
            defer { _ = unsafe dlclose(handle) }
            let expected = unsafe dlsym(handle, "getpid").map { UnsafeRawPointer($0) }
            let found = try unsafe Loader.Symbol.lookup(name: "getpid", in: .default)
            #expect(unsafe found == expected)
        }

        @Test
        func `a name that already stands as a C string is found as its literal is`() throws {
            let expected = try unsafe Loader.Symbol.lookup(name: "getpid", in: .default)
            let found = try "getpid".withCString { try unsafe Loader.Symbol.lookup(name: $0, in: .default) }
            #expect(unsafe found == expected)
        }

        @Test
        func `a symbol that no image has is an error`() {
            #expect(throws: Loader.Error.self) {
                _ = try unsafe Loader.Symbol.lookup(name: "rule_codes_no_such_symbol", in: .default)
            }
        }
    }
#endif
