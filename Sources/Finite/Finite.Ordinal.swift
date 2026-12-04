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

        @_disfavoredOverload
        @available(*, deprecated, renamed: "init(exactly:)")
        @inlinable
        public init?(_ value: Int) {
            self.init(exactly: value)
        }

        @inlinable
        public init(_unchecked position: Ordinal::Ordinal) {
            precondition(
                N > 0 && position.rawValue < UInt(N),
                "Position lies outside the finite domain"
            )
            self.underlying = position
        }

        @_disfavoredOverload
        @available(*, deprecated, message: "rewrite: Self.init(_unchecked: Ordinal(UInt($0)))")
        @inlinable
        public init(_unchecked value: Int) {
            self.init(_unchecked: (), position: value)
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

extension Ordinal::Ordinal {

    @available(*, deprecated, message: "rewrite: Finite.Ordinal<$0>")
    public typealias Finite<let N: Int> = Finite::Finite.Ordinal<N>
}
