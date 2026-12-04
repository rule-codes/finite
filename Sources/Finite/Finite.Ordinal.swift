public import Ordinal

extension Finite::Finite {

    @frozen
    public struct Ordinal<let N: Int> {

        public let underlying: Ordinal::Ordinal

        @inlinable
        public init?(_ position: Ordinal::Ordinal) {
            guard N > 0, position.rawValue < UInt(N) else { return nil }
            self.underlying = position
        }

        @inlinable
        public init?(exactly value: Int) {
            guard value >= 0, value < N else { return nil }
            self.underlying = Ordinal::Ordinal(UInt(value))
        }

        @inlinable
        public init(_unchecked position: Ordinal::Ordinal) {
            precondition(
                N > 0 && position.rawValue < UInt(N),
                "Position lies outside the finite domain"
            )
            self.underlying = position
        }
    }
}

extension Finite::Finite.Ordinal: Swift::Hashable {}

extension Finite::Finite.Ordinal: Swift::Sendable {}

extension Finite::Finite.Ordinal {

    @usableFromInline
    init(_unchecked: Void, position value: Int) {
        precondition(value >= 0 && value < N, "Position lies outside the finite domain")
        self.underlying = Ordinal::Ordinal(UInt(value))
    }
}
