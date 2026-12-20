#if Loader
    #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

        public import Apple_Darwin
        public import Tagged
        public import Cardinal

        extension Apple.Darwin.Loader.Image {

            public typealias Count = Tagged<Apple.Darwin.Loader.Image, Cardinal>
        }

    #endif
#endif
