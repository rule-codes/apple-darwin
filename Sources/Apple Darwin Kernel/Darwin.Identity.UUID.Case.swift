#if canImport(Darwin)
    public import Apple_Darwin

    extension Apple_Darwin::Darwin.Identity.UUID {

        public enum Case: Sendable, Equatable {

            case lower

            case upper
        }
    }

    extension Apple_Darwin::Darwin.Identity.UUID.Case {

        @available(*, deprecated, renamed: "lower")
        public static var lowercased: Self { .lower }

        @available(*, deprecated, renamed: "upper")
        public static var uppercased: Self { .upper }
    }
#endif
