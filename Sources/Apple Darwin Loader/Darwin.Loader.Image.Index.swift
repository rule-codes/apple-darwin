#if Loader
    #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

        public import Apple_Darwin
        public import Tagged
        public import Ordinal

        extension Apple_Darwin::Darwin.Loader.Image {

            public typealias Index = Tagged<Apple_Darwin::Darwin.Loader.Image, Ordinal>
        }

    #endif
#endif
