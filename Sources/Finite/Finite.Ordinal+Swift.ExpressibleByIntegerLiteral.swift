public import Ordinal

extension Finite::Finite.Ordinal: Swift::ExpressibleByIntegerLiteral {

    @_disfavoredOverload
    @inlinable
    public init(integerLiteral value: UInt) {
        self.init(_unchecked: Ordinal::Ordinal(value))
    }
}
