public import Cardinal
public import Difference
public import Ordinal

#if Tagged
    public import Tagged
#endif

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

extension Finite::Finite.Ordinal: Swift::CustomStringConvertible {

    public var description: String { underlying.description }
}

#if Tagged
    extension Finite::Finite.Ordinal {

        public typealias Domain = Finite::Finite.Bound<N>

        public typealias Underlying = Ordinal::Ordinal

        public typealias Count = Tagged::Tagged<Domain, Cardinal::Cardinal>

        public typealias Offset = Tagged::Tagged<Domain, Difference::Difference>
    }
#endif

extension Finite::Finite.Ordinal {

    @usableFromInline
    init(_unchecked: Void, position value: Int) {
        precondition(value >= 0 && value < N, "Position lies outside the finite domain")
        self.underlying = Ordinal::Ordinal(UInt(value))
    }
}

extension Finite::Finite.Ordinal {

    @inlinable
    public static func capacity() -> Cardinal::Cardinal {
        Finite::Finite.Bound<N>.capacity
    }

    @inlinable
    public static func max() -> Self? {
        guard N > 0 else { return nil }
        return Self(_unchecked: (), position: N - 1)
    }
}

extension Finite::Finite.Ordinal {

    @inlinable
    public func successor() -> Self? {
        let next = underlying.successor.saturating()
        guard next < Self.capacity() else { return nil }
        return Self(_unchecked: next)
    }

    @inlinable
    public func predecessor() -> Self? {
        guard underlying > .zero else { return nil }
        return Self(_unchecked: underlying.predecessor.saturating())
    }
}

extension Finite::Finite.Ordinal {

    @inlinable
    public func offset(by delta: Difference::Difference) -> Self? {
        guard N > 0, let steps = Int(exactly: delta) else { return nil }
        let result = Int(bitPattern: underlying).addingReportingOverflow(steps)
        guard !result.overflow, result.partialValue >= 0, result.partialValue < N else { return nil }
        return Self(_unchecked: (), position: result.partialValue)
    }

    @inlinable
    public func clamped(offsetBy delta: Difference::Difference) -> Self {
        precondition(N > 0 && underlying < Self.capacity(), "Clamping requires a valid bounded ordinal")
        if let result = offset(by: delta) { return result }
        return delta < .zero ? Self(_unchecked: .zero) : Self(_unchecked: (), position: N - 1)
    }
}

extension Finite::Finite.Ordinal {

    @inlinable
    public func distance(to other: Self) -> Difference::Difference {
        other.underlying - underlying
    }
}

extension Finite::Finite.Ordinal {

    @inlinable
    public func complement() -> Self {
        Self(_unchecked: (), position: N - 1 - Int(bitPattern: underlying))
    }
}

extension Finite::Finite.Ordinal {

    @inlinable
    public func injected<let M: Int>()
        -> Finite::Finite.Ordinal<M>
    {
        precondition(
            N > 0 && M >= N && underlying < Self.capacity(),
            "Injection requires a valid source ordinal and an equal or larger destination domain"
        )
        return Finite::Finite.Ordinal<M>(_unchecked: underlying)
    }

    @inlinable
    public func projected<let M: Int>()
        -> Finite::Finite.Ordinal<M>?
    {
        guard M > 0, underlying < Finite::Finite.Ordinal<M>.capacity() else { return nil }
        return Finite::Finite.Ordinal<M>(_unchecked: underlying)
    }
}

extension Finite::Finite.Ordinal {

    @inlinable
    public func decomposed<let Rows: Int, let Columns: Int>()
        -> (
            row: Finite::Finite.Ordinal<Rows>,
            column: Finite::Finite.Ordinal<Columns>
        )?
    {
        guard Rows > 0, Columns > 0 else { return nil }
        let capacity = Rows.multipliedReportingOverflow(by: Columns)
        guard !capacity.overflow, capacity.partialValue == N else { return nil }
        let position = Int(bitPattern: underlying)
        let row = position / Columns
        let column = position % Columns
        return (
            Finite::Finite.Ordinal<Rows>(
                _unchecked: Ordinal::Ordinal(UInt(row))
            ),
            Finite::Finite.Ordinal<Columns>(
                _unchecked: Ordinal::Ordinal(UInt(column))
            )
        )
    }

    @inlinable
    public static func composed<let Rows: Int, let Columns: Int>(
        row: Finite::Finite.Ordinal<Rows>,
        column: Finite::Finite.Ordinal<Columns>
    ) -> Self? {
        guard Rows > 0, Columns > 0 else { return nil }
        let capacity = Rows.multipliedReportingOverflow(by: Columns)
        guard !capacity.overflow, capacity.partialValue == N else { return nil }
        let rowPosition = Int(bitPattern: row.underlying)
        let columnPosition = Int(bitPattern: column.underlying)
        let position = rowPosition * Columns + columnPosition
        return Self(_unchecked: (), position: position)
    }
}

extension Finite::Finite.Ordinal {

    @inlinable
    public static var zero: Self { Self(_unchecked: Ordinal::Ordinal.zero) }

    @inlinable
    public var position: Ordinal::Ordinal { underlying }
}

extension Finite::Finite.Ordinal: Swift::CaseIterable {}

extension Finite::Finite.Ordinal: Swift::Comparable {

    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.underlying < rhs.underlying
    }

    @inlinable
    public static func min(_ a: Self, _ b: Self) -> Self {
        a.underlying <= b.underlying ? a : b
    }

    @inlinable
    public static func max(_ a: Self, _ b: Self) -> Self {
        a.underlying >= b.underlying ? a : b
    }
}

extension Finite::Finite.Ordinal: Swift::ExpressibleByIntegerLiteral {

    @_disfavoredOverload
    @inlinable
    public init(integerLiteral value: UInt) {
        self.init(_unchecked: Ordinal::Ordinal(value))
    }
}
