#if Loader
    #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

        public import Apple_Darwin
        internal import Loader
        internal import Tagged
        internal import Ordinal

        extension Apple.Darwin.Loader.Section {

            @safe
            public struct AllSectionsSequence: @unsafe Swift.Sequence {
                let name: Loader.Section.Name
            }
        }

        extension Apple.Darwin.Loader.Section.AllSectionsSequence {
            public func makeIterator() -> Iterator {
                Iterator(name: name, currentIndex: .zero)
            }
        }

    #endif
#endif
