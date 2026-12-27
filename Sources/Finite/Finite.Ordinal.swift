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
            guard position.rawValue < UInt(clamping: N) else { return nil }
            self.underlying = position
        }

        @inlinable
        public init?(exactly value: Int) {
            guard value >= 0, value < N else { return nil }
            self.underlying = Ordinal::Ordinal(UInt(value))
        }

        @inlinable
        public init(_unchecked position: Ordinal::Ordinal) {
            precondition(position.rawValue < UInt(clamping: N), "Position lies outside the finite domain")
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
        Self(exactly: N &- 1)
    }
}

extension Finite::Finite.Ordinal {

    @inlinable
    public func successor() -> Self? {
        Self(underlying.successor.saturating())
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
        guard let steps = Int(exactly: delta) else { return nil }
        return Self(exactly: Int(bitPattern: underlying) &+ steps)
    }

    @inlinable
    public func clamped(offsetBy delta: Difference::Difference) -> Self {
        offset(by: delta) ?? Self(_unchecked: (), position: delta < .zero ? 0 : N &- 1)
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
        Self(_unchecked: Ordinal::Ordinal(UInt(clamping: N) &- 1 - UInt(Cardinal::Cardinal(underlying))))
    }
}

extension Finite::Finite.Ordinal {

    @inlinable
    public func projected<let M: Int>()
        -> Finite::Finite.Ordinal<M>?
    {
        Finite::Finite.Ordinal<M>(underlying)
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
        let columns = UInt(clamping: Columns)
        let capacity = Rows.multipliedReportingOverflow(by: Columns)
        guard columns >= 1, !capacity.overflow, capacity.partialValue == N,
            let row = Finite::Finite.Ordinal<Rows>(exactly: Int(bitPattern: UInt(Cardinal::Cardinal(underlying)) / columns)),
            let column = Finite::Finite.Ordinal<Columns>(exactly: Int(bitPattern: UInt(Cardinal::Cardinal(underlying)) % columns))
        else { return nil }
        return (row, column)
    }

    @inlinable
    public static func composed<let Rows: Int, let Columns: Int>(
        row: Finite::Finite.Ordinal<Rows>,
        column: Finite::Finite.Ordinal<Columns>
    ) -> Self? {
        let capacity = Rows.multipliedReportingOverflow(by: Columns)
        guard !capacity.overflow, capacity.partialValue == N else { return nil }
        return Self(exactly: Int(bitPattern: UInt(Cardinal::Cardinal(row.underlying)) &* UInt(clamping: Columns) &+ UInt(Cardinal::Cardinal(column.underlying))))
    }
}

extension Finite::Finite.Ordinal {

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
        Swift::min(a, b)
    }

    @inlinable
    public static func max(_ a: Self, _ b: Self) -> Self {
        Swift::max(a, b)
    }
}

extension Finite::Finite.Ordinal: Swift::ExpressibleByIntegerLiteral {

    @_disfavoredOverload
    @inlinable
    public init(integerLiteral value: UInt) {
        self.init(_unchecked: Ordinal::Ordinal(value))
    }
}
