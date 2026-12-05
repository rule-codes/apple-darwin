import ISO_9945

#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    extension Darwin.Kernel {

        @available(*, deprecated, renamed: "Event.Queue")
        public typealias Kqueue = Event.Queue
    }

#endif
