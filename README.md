# apple-darwin

Use this package when you need what Darwin offers beyond POSIX: kqueue, file cloning, extended attributes, `sysctl`, the images and sections dyld has loaded, and Spotlight metadata attributes, written and read with their values. Each area is its own product. Start from `Darwin.Kernel.Event.Queue` for kqueue, `Darwin.Kernel.File.Clone` or `Darwin.Kernel.Copy.Clone` for cloning, `Darwin.File.Stats` for file status with birth time, `Darwin.Loader.Image` and `Darwin.Loader.Section` for loaded images, and `Darwin.Metadata.Attribute` for Spotlight. For calls POSIX already defines, use iso-9945.

## Laws

- `Darwin.File.Stats` reads a negative device number, such as the -1 Darwin reports for a socket, as its 32-bit unsigned bit pattern instead of trapping.
- `Darwin.Kernel.Copy.Clone.file(from:to:)` reports both `EACCES` and `EPERM` as a permission failure, and `EINVAL`, `ENOTSUP`, `EOPNOTSUPP` and `ENOSYS` all as unsupported. Any errno without its own meaning is passed through with its code.
- `Darwin.Kernel.Event.Queue.Event.Data` holds a pointer's bit pattern. A nil pointer becomes zero, and zero turns back into a nil pointer.
- For `Darwin.Kernel.Event.Queue.Flags` and `Darwin.Kernel.Event.Queue.Filter.Flags`, `contains(_:)` asks whether every bit of its argument is set, so any value contains `none`. Combining a flag with itself or with `none` leaves it unchanged.
- A timer (`Darwin.Kernel.Event.Queue.Filter.timer`) counts its `filterData` in milliseconds unless its flags name `seconds`, `microseconds`, `nanoseconds` or `machTime`. It is an interval from now unless the flags hold `absolute`, and it stops while the Mac sleeps unless they hold `continuous`. The event it delivers holds in `filterData` how many times it fired.
- `Clock.Continuous.now` reads CLOCK_MONOTONIC_RAW, which counts while the machine sleeps. `Clock.Suspending.now` reads CLOCK_UPTIME_RAW, which stops.
- With `Apple Darwin Kernel System`, `CPU.Core.count` is the number of physical cores and is never less than one. `CPU.NUMA.state` is always unavailable, because Darwin exposes no NUMA topology.
- A Spotlight attribute is carried on a file by the extended attribute named `com.apple.metadata:` followed by the attribute's name, such as `com.apple.metadata:kMDItemTitle`.
- `Darwin.Metadata.Attribute<Value>` fixes the type of its value: `kMDItemTitle` and `kMDItemDescription` take a `String`, `kMDItemAuthors` and `kMDItemRecipients` a `[String]`. A value of another type does not compile. `write` stores the value as a binary property list, byte for byte as CoreFoundation writes it; `read` throws `Darwin.Metadata.Error.plist` when the stored bytes are not a property list of the attribute's type.
