#if canImport(Darwin)
    public import Apple_Darwin

    extension Apple.Darwin.Identity.UUID {

        public enum Case: Sendable, Equatable {

            case lower

            case upper
        }
    }
#endif
