public import Cardinal
public import Ordinal

extension Bool: Finite.Enumerable {
    public static var count: Cardinal { Cardinal(UInt(2)) }
    public var ordinal: Ordinal { Ordinal(UInt(self ? 1 : 0)) }
    public init(_unchecked: Void, ordinal: Ordinal) {
        precondition(ordinal.rawValue < 2, "Boolean ordinal is out of range")
        self = ordinal.rawValue == 1
    }
}
