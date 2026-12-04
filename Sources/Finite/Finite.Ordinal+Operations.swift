public import Cardinal
public import Difference
public import Ordinal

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
        let next = underlying.rawValue + 1
        guard next < Finite::Finite.Bound<N>.capacity.rawValue else { return nil }
        return Self(_unchecked: Ordinal::Ordinal(next))
    }

    @inlinable
    public func predecessor() -> Self? {
        guard underlying.rawValue > 0 else { return nil }
        return Self(_unchecked: Ordinal::Ordinal(underlying.rawValue - 1))
    }
}

extension Finite::Finite.Ordinal {

    @inlinable
    public func offset(by delta: Difference::Difference) -> Self? {
        guard N > 0, let steps = Int(exactly: delta) else { return nil }
        let result = Int(underlying.rawValue).addingReportingOverflow(steps)
        guard !result.overflow, result.partialValue >= 0, result.partialValue < N else { return nil }
        return Self(_unchecked: (), position: result.partialValue)
    }

    @_disfavoredOverload
    @available(*, deprecated, message: "rewrite: offset(by: Difference($0))")
    @inlinable
    public func offset(by delta: Int) -> Self? {
        offset(by: Difference::Difference(delta))
    }

    @inlinable
    public func clamped(offsetBy delta: Difference::Difference) -> Self {
        precondition(N > 0 && underlying.rawValue < UInt(N), "Clamping requires a valid bounded ordinal")
        if let result = offset(by: delta) { return result }
        return delta < .zero ? Self(_unchecked: .zero) : Self(_unchecked: (), position: N - 1)
    }

    @_disfavoredOverload
    @available(*, deprecated, message: "rewrite: clamped(offsetBy: Difference($0))")
    @inlinable
    public func clamped(offsetBy delta: Int) -> Self {
        clamped(offsetBy: Difference::Difference(delta))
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
        Self(_unchecked: (), position: N - 1 - Int(bitPattern: underlying.rawValue))
    }
}

extension Finite::Finite.Ordinal {

    @inlinable
    public func injected<let M: Int>()
        -> Finite::Finite.Ordinal<M>
    {
        precondition(
            N > 0 && M >= N && underlying.rawValue < UInt(N),
            "Injection requires a valid source ordinal and an equal or larger destination domain"
        )
        return Finite::Finite.Ordinal<M>(_unchecked: underlying)
    }

    @inlinable
    public func projected<let M: Int>()
        -> Finite::Finite.Ordinal<M>?
    {
        guard M > 0, underlying.rawValue < UInt(M) else { return nil }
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
        let position = Int(underlying.rawValue)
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
        let rowPosition = Int(row.underlying.rawValue)
        let columnPosition = Int(column.underlying.rawValue)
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
