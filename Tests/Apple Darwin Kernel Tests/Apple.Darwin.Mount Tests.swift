import Apple_Darwin_Kernel
import Error
@_spi(Syscall) import ISO_9945
import Standard_Library_Extensions_Test_Support
import Testing

#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    import Darwin
#endif

enum `Apple.Darwin.Mount Tests` {}

extension `Apple.Darwin.Mount Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `Apple.Darwin.Mount Tests`.Test.Unit {
    typealias Mount = Apple.Darwin.Mount

    @Test func `a mount differs from one that is mounted another way`() {
        let mount = Mount(id: 1, kind: "apfs", point: "/", source: "/dev/disk3s1s1", owner: 0, options: [.readOnly, .local])
        var other = mount
        #expect(other == mount)
        other.options.remove(.readOnly)
        #expect(other != mount)
        #expect(other.options == .local)
    }
}

#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    extension `Apple.Darwin.Mount Tests`.Test.Unit {
        @Test func `each option has the value of its constant`() {
            let options: [(Mount.Options, UInt32)] = [
                (.readOnly, UInt32(MNT_RDONLY)), (.synchronous, UInt32(MNT_SYNCHRONOUS)),
                (.noExecution, UInt32(MNT_NOEXEC)), (.noSetUserID, UInt32(MNT_NOSUID)),
                (.noDevices, UInt32(MNT_NODEV)), (.union, UInt32(MNT_UNION)),
                (.asynchronous, UInt32(MNT_ASYNC)), (.contentProtection, UInt32(MNT_CPROTECT)),
                (.exported, UInt32(MNT_EXPORTED)), (.removable, UInt32(MNT_REMOVABLE)),
                (.quarantine, UInt32(MNT_QUARANTINE)), (.local, UInt32(MNT_LOCAL)),
                (.quota, UInt32(MNT_QUOTA)), (.root, UInt32(MNT_ROOTFS)),
                (.hidden, UInt32(MNT_DONTBROWSE)), (.ignoresOwnership, UInt32(MNT_IGNORE_OWNERSHIP)),
                (.automounted, UInt32(MNT_AUTOMOUNTED)), (.journaled, UInt32(MNT_JOURNALED)),
                (.noExtendedAttributes, UInt32(MNT_NOUSERXATTR)), (.noAccessTime, UInt32(MNT_NOATIME)),
                (.snapshot, UInt32(MNT_SNAPSHOT)),
            ]
            for (option, constant) in options { #expect(option.rawValue == constant) }
        }
    }

#endif

#if os(macOS)

    extension `Apple.Darwin.Mount Tests`.Test.Unit {
        @Test func `the root volume is a local APFS volume mounted at the root`() throws {
            let root: Path = "/"
            let mount = try Mount(containing: root.view)
            var expected = statfs()
            try #require(unsafe statfs("/", &expected) == 0)
            #expect(mount.kind == "apfs")
            #expect(mount.point == root)
            #expect(!mount.source.isEmpty)
            #expect(mount.owner == .init(_unchecked: expected.f_owner))
            #expect(mount.options.rawValue == expected.f_flags)
            #expect(mount.options.contains(.local))
            #expect(try Apple.Darwin.Kernel.File.Clone.Capability.probe(at: root.view) == .reflink)
        }

        @Test(.hang) func `a path and a descriptor of one file lie on one mount of the table`() throws {
            let devices: Path = "/dev"
            let raw = unsafe open("/dev/null", O_RDONLY | O_CLOEXEC)
            try #require(raw >= 0)
            let descriptor = ISO.`9945`.Kernel.Descriptor(_rawValue: raw)
            let mount = try Mount(containing: devices.view)
            #expect(mount.kind == "devfs")
            #expect(mount.point == devices)
            #expect(try Mount(containing: descriptor) == mount)
            #expect(try Mount.all().contains { $0.id == mount.id && $0.point == devices })
            #expect(try Apple.Darwin.Kernel.File.Clone.Capability.probe(at: devices.view) == .none)
        }

        @Test func `the table of all mounts holds the root once`() throws {
            #expect(try Mount.all().filter { $0.point == "/" }.count == 1)
        }
    }

    extension `Apple.Darwin.Mount Tests`.Test.`Edge Case` {
        @Test func `a path that is not there and no descriptor are refused`() {
            let missing: Path = "/nowhere/file"
            #expect(throws: Error::Error(code: .ENOENT)) { try Apple.Darwin.Mount(containing: missing.view) }
            #expect(throws: Error::Error(code: .posix(EBADF))) {
                try Apple.Darwin.Mount(containing: ISO.`9945`.Kernel.Descriptor.invalid)
            }
        }
    }

#endif
