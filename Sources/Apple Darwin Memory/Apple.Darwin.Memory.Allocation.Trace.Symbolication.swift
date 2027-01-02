#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    internal import Cardinal
    import Apple_Darwin_Memory_Shims

    extension Apple.Darwin.Memory.Allocation.Trace {

        public static func frames(_ addresses: some Swift.Sequence<UInt>) -> [UInt: Frame] {
            unrecorded { names(addresses) }
        }

        private static func names(_ addresses: some Swift.Sequence<UInt>) -> [UInt: Frame] {
            var frames: [UInt: Frame] = [:]
            for address in addresses where frames[address] == nil {
                var module: UnsafePointer<CChar>?
                var symbol: UnsafePointer<CChar>?
                var base: UInt = 0
                var symbolAddress: UInt = 0
                let found = unsafe darwin_allocation_trace_locate(address, &module, &base, &symbol, &symbolAddress)
                guard found != 0, let module = unsafe module else { continue }
                if let symbol = unsafe symbol {
                    frames[address] = Frame(
                        module: unsafe String(cString: module),
                        symbol: unsafe String(cString: symbol),
                        offset: Cardinal(address - symbolAddress)
                    )
                } else {
                    frames[address] = Frame(
                        module: unsafe String(cString: module),
                        symbol: nil,
                        offset: Cardinal(address - base)
                    )
                }
            }
            return frames
        }
    }

#endif
