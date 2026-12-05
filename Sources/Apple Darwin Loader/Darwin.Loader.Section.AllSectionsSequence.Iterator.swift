#if Loader
    #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

        public import Apple_Darwin
        internal import Loader_Vocabulary
        internal import Tagged
        internal import Cardinal
        internal import Ordinal

        extension Apple_Darwin::Darwin.Loader.Section.AllSectionsSequence {

            @safe
            public struct Iterator: @unsafe IteratorProtocol {
                let name: Apple_Darwin::Darwin.Loader.Section.Name
                var currentIndex: Apple_Darwin::Darwin.Loader.Image.Index
            }
        }

        extension Apple_Darwin::Darwin.Loader.Section.AllSectionsSequence.Iterator {
            public mutating func next() -> Apple_Darwin::Darwin.Loader.Section.Bounds? {
                let end = Apple_Darwin::Darwin.Loader.Image.count.map(Ordinal.init)

                while currentIndex < end {
                    let index = currentIndex
                    currentIndex += .one

                    guard let header = Apple_Darwin::Darwin.Loader.Image.header(at: index) else {
                        continue
                    }

                    guard !header.isInSharedCache else {
                        continue
                    }

                    if let bounds = Apple_Darwin::Darwin.Loader.Section.data(
                        for: name,
                        in: header
                    ) {
                        return bounds
                    }
                }

                return nil
            }
        }

    #endif
#endif
