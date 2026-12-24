public import ISO_9945
import Product_Macro

extension Apple.Darwin {

    @Memberwise
    public struct Mount: Sendable, Hashable {

        public var id: ISO.`9945`.Kernel.File.System.ID

        public var kind: Swift::String

        public var point: Path

        public var source: Swift::String

        public var owner: ISO.`9945`.Kernel.User.ID

        public var options: Options
    }
}
