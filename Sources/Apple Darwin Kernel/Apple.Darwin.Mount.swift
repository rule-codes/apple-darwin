public import ISO_9945

extension Apple.Darwin {

    public struct Mount: Sendable, Hashable {

        public var id: ISO.`9945`.Kernel.File.System.ID

        public var kind: Swift::String

        public var point: Path

        public var source: Swift::String

        public var owner: ISO.`9945`.Kernel.User.ID

        public var options: Options

        public init(
            id: ISO.`9945`.Kernel.File.System.ID,
            kind: Swift::String,
            point: Path,
            source: Swift::String,
            owner: ISO.`9945`.Kernel.User.ID,
            options: Options
        ) {
            self.id = id
            self.kind = kind
            self.point = point
            self.source = source
            self.owner = owner
            self.options = options
        }
    }
}
