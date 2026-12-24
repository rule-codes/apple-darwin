#if Loader
    #if canImport(Darwin)

        public import Loader
        internal import ISO_9945
        internal import ISO_9945_Loader
        internal import Darwin_Kernel_Shims

        extension Loader.Symbol.Scope {

            @unsafe
            fileprivate var dlsymHandle: UnsafeMutableRawPointer? {
                switch unsafe self {
                case .handle(let h):
                    return unsafe h.address

                case .default:
                    return unsafe swift_RTLD_DEFAULT()

                case .next:
                    return unsafe swift_RTLD_NEXT()
                }
            }
        }

        extension Loader.Symbol {

            @unsafe
            public static func lookup(
                name: Swift::String,
                in scope: Scope
            ) throws(Loader.Error) -> UnsafeRawPointer {
                try name.withCString { cName throws(Loader.Error) in
                    try unsafe Loader.Symbol.lookup(name: cName, handle: scope.dlsymHandle)
                }
            }
        }

    #endif
#endif
