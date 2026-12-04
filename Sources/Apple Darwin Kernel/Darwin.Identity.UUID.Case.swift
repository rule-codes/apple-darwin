#if canImport(Darwin)
    public import Apple_Darwin

    extension Apple_Darwin::Darwin.Identity.UUID {

        /// The case of the hexadecimal letters `a` to `f` in a UUID's text.
        public enum Case: Sendable, Equatable {

            case lowercased

            case uppercased
        }
    }
#endif
