import Ordinal

extension Finite::Finite.Ordinal: Swift::CustomStringConvertible {

    public var description: String { underlying.description }
}
