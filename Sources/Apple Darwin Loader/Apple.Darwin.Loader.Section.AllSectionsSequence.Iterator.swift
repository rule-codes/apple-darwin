#if Loader
    #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

        public import Apple_Darwin
        internal import Loader
        internal import Tagged
        internal import Cardinal
        internal import Ordinal

        extension Apple.Darwin.Loader.Section.AllSectionsSequence {

            @safe
            public struct Iterator: @unsafe IteratorProtocol {
                let name: Apple.Darwin.Loader.Section.Name
                var currentIndex: Apple.Darwin.Loader.Image.Index
            }
        }

        extension Apple.Darwin.Loader.Section.AllSectionsSequence.Iterator {
            public mutating func next() -> Apple.Darwin.Loader.Section.Bounds? {
                let end = Apple.Darwin.Loader.Image.count.map(Ordinal.init)

                while currentIndex < end {
                    let index = currentIndex
                    currentIndex += .one

                    guard let header = Apple.Darwin.Loader.Image.header(at: index) else {
                        continue
                    }

                    guard !header.isInSharedCache else {
                        continue
                    }

                    if let bounds = Apple.Darwin.Loader.Section.data(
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
