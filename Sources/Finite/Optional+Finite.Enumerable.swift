public import Cardinal
public import Ordinal

extension Optional: Finite.Enumerable where Wrapped: Finite.Enumerable {
    public static var count: Cardinal {
        do { return try Wrapped.count.add.exact(.one) } catch {
            preconditionFailure("Finite sum cardinality exceeds UInt")
        }
    }
    public var ordinal: Ordinal {
        switch self {
        case .none: return Ordinal(UInt(0))
        case .some(let value): return value.ordinal + Cardinal.one
        }
    }
    public init(_unchecked: Void, ordinal: Ordinal) {
        precondition(ordinal < Self.count, "Optional ordinal is out of range")
        self =
            ordinal == .zero
            ? .none
            : .some(Wrapped(_unchecked: (), ordinal: ordinal.predecessor.saturating()))
    }
}
