public import Cardinal
public import Ordinal

extension Optional: Finite.Enumerable where Wrapped: Finite.Enumerable {
    @inlinable
    public static var count: Cardinal {
        do { return try Wrapped.count.add.exact(.one) } catch {
            preconditionFailure("Finite sum cardinality exceeds UInt")
        }
    }

    @inlinable
    public var ordinal: Ordinal {
        switch self {
        case .none: return Ordinal(UInt(0))
        case .some(let value): return value.ordinal.successor.saturating()
        }
    }

    @inlinable
    public init(_unchecked: Void, ordinal: Ordinal) {
        guard ordinal > .zero else {
            self = .none
            return
        }
        guard let wrapped = Wrapped(ordinal.predecessor.saturating()) else {
            preconditionFailure("Optional ordinal is out of range")
        }
        self = .some(wrapped)
    }
}
