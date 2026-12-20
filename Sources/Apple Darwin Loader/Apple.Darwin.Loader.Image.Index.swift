#if Loader
    #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

        public import Apple_Darwin
        public import Tagged
        public import Ordinal

        extension Apple.Darwin.Loader.Image {

            public typealias Index = Tagged<Apple.Darwin.Loader.Image, Ordinal>
        }

    #endif
#endif
