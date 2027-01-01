#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    @_spi(Syscall) import ISO_9945
    import Apple_Darwin_Kernel
    import Darwin
    import ISO_9945_Kernel_Socket
    import Standard_Library_Extensions_Test_Support
    import Testing

    extension Apple.Darwin.Kernel.Socket.Send {
        @Suite(.hang) struct Test {}
    }

    extension Apple.Darwin.Kernel.Socket.Send.Test {
        @Test func `a part of a file arrives on the socket`() throws {
            var template = Array("/tmp/apple-darwin-send-XXXXXX".utf8CString)
            let made = template.withUnsafeMutableBufferPointer { unsafe mkstemp($0.baseAddress!) }
            try #require(made >= 0)
            let file = ISO.`9945`.Kernel.Descriptor(_rawValue: made)
            defer { _ = template.withUnsafeBufferPointer { unsafe unlink($0.baseAddress!) } }
            let text = Array("hello world".utf8)
            let written = unsafe write(file._rawValue, text, text.count)
            try #require(written == text.count)
            let pair = try ISO.`9945`.Kernel.Socket.Pair.create()
            var offset = ISO.`9945`.Kernel.File.Offset(6)

            let sent = try Apple.Darwin.Kernel.Socket.Send.file(file, offset: &offset, count: 5, to: pair.first)

            #expect(sent == 5)
            #expect(offset == ISO.`9945`.Kernel.File.Offset(11))
            var bytes = [UInt8](repeating: 0, count: 16)
            let received = unsafe recv(pair.second._rawValue, &bytes, bytes.count, MSG_DONTWAIT)
            try #require(received == 5)
            #expect(String(decoding: bytes[..<5], as: UTF8.self) == "world")
        }
    }

#endif
