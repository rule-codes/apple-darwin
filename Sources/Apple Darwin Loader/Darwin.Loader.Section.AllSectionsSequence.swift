#if Loader
    #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

        public import Apple_Darwin
        internal import Loader_Vocabulary
        internal import Tagged
        internal import Ordinal

        extension Apple_Darwin::Darwin.Loader.Section {

            @safe
            public struct AllSectionsSequence: @unsafe Swift.Sequence {
                let name: Name
            }
        }

        extension Apple_Darwin::Darwin.Loader.Section.AllSectionsSequence {
            public func makeIterator() -> Iterator {
                Iterator(name: name, currentIndex: .zero)
            }
        }

    #endif
#endif
