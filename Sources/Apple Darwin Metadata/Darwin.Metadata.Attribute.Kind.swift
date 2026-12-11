public import Apple_Darwin

extension Apple_Darwin::Darwin.Metadata.Attribute {

    public indirect enum Kind: Sendable, Hashable {

        case string

        case array(Kind)
    }
}
