public import Apple_Darwin

extension Apple.Darwin.Metadata.Attribute {

    public indirect enum Kind: Sendable, Hashable {

        case string

        case array(Kind)
    }
}
