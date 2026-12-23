#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    import Apple_Darwin_Kernel
    import Darwin
    import Error
    import ISO_9945
    import Testing

    @Suite
    struct `Error.Code Tests` {}

    extension `Error.Code Tests` {
        static let platform: [(code: Error::Error.Code, number: Int32)] = [
            (.EAUTH, EAUTH),
            (.EBADARCH, EBADARCH),
            (.EBADEXEC, EBADEXEC),
            (.EBADMACHO, EBADMACHO),
            (.EBADRPC, EBADRPC),
            (.EDEVERR, EDEVERR),
            (.EFTYPE, EFTYPE),
            (.EHOSTDOWN, EHOSTDOWN),
            (.ENEEDAUTH, ENEEDAUTH),
            (.ENOATTR, ENOATTR),
            (.ENODATA, ENODATA),
            (.ENOPOLICY, ENOPOLICY),
            (.ENOSR, ENOSR),
            (.ENOSTR, ENOSTR),
            (.ENOTBLK, ENOTBLK),
            (.ENOTCAPABLE, ENOTCAPABLE),
            (.EPFNOSUPPORT, EPFNOSUPPORT),
            (.EPROCLIM, EPROCLIM),
            (.EPROCUNAVAIL, EPROCUNAVAIL),
            (.EPROGMISMATCH, EPROGMISMATCH),
            (.EPROGUNAVAIL, EPROGUNAVAIL),
            (.EPWROFF, EPWROFF),
            (.EQFULL, EQFULL),
            (.EREMOTE, EREMOTE),
            (.ERPCMISMATCH, ERPCMISMATCH),
            (.ESHLIBVERS, ESHLIBVERS),
            (.ESHUTDOWN, ESHUTDOWN),
            (.ETIME, ETIME),
            (.ETOOMANYREFS, ETOOMANYREFS),
            (.EUSERS, EUSERS),
        ]

        static let standard: [Error::Error.Code] = [
            .E2BIG, .EACCES, .EADDRINUSE, .EADDRNOTAVAIL, .EAFNOSUPPORT, .EAGAIN, .EALREADY, .EBADF, .EBADMSG, .EBUSY, .ECANCELED, .ECHILD,
            .ECONNABORTED, .ECONNREFUSED, .ECONNRESET, .EDEADLK, .EDESTADDRREQ, .EDOM, .EDQUOT, .EEXIST, .EFAULT, .EFBIG, .EHOSTUNREACH, .EIDRM,
            .EILSEQ, .EINPROGRESS, .EINTR, .EINVAL, .EIO, .EISCONN, .EISDIR, .ELOOP, .EMFILE, .EMLINK, .EMSGSIZE, .EMULTIHOP, .ENAMETOOLONG,
            .ENETDOWN, .ENETRESET, .ENETUNREACH, .ENFILE, .ENOBUFS, .ENODEV, .ENOENT, .ENOEXEC, .ENOLCK, .ENOLINK, .ENOMEM, .ENOMSG, .ENOPROTOOPT,
            .ENOSPC, .ENOSYS, .ENOTCONN, .ENOTDIR, .ENOTEMPTY, .ENOTRECOVERABLE, .ENOTSOCK, .ENOTSUP, .ENOTTY, .ENXIO, .EOPNOTSUPP, .EOVERFLOW,
            .EOWNERDEAD, .EPERM, .EPIPE, .EPROTO, .EPROTONOSUPPORT, .EPROTOTYPE, .ERANGE, .EROFS, .ESOCKTNOSUPPORT, .ESPIPE, .ESRCH, .ESTALE,
            .ETIMEDOUT, .ETXTBSY, .EWOULDBLOCK, .EXDEV,
        ]
    }

    extension `Error.Code Tests` {
        @Test(arguments: `Error.Code Tests`.platform)
        func `a name only Darwin has equals the C library's number`(code: Error::Error.Code, number: Int32) {
            #expect(code.posix == number)
        }

        @Test(arguments: `Error.Code Tests`.platform)
        func `a name only Darwin has has a message`(code: Error::Error.Code, number: Int32) throws {
            let message = try #require(code.posixMessage)
            #expect(!message.isEmpty)
            #expect(!message.hasPrefix("Unknown error"))
        }

        @Test
        func `only EAGAIN has a second name`() {
            let names = `Error.Code Tests`.standard + `Error.Code Tests`.platform.map(\.code)
            let shared = Dictionary(grouping: names, by: \.self).filter { $0.value.count > 1 }
            #expect(Set(shared.keys) == [.EAGAIN])
            #expect(shared.values.allSatisfy { $0.count == 2 })
        }

        @Test
        func `every error number of Darwin has a name`() {
            let names = `Error.Code Tests`.standard + `Error.Code Tests`.platform.map(\.code)
            #expect(Set(names.compactMap(\.posix)) == Set(1...ELAST))
        }
    }
#endif
