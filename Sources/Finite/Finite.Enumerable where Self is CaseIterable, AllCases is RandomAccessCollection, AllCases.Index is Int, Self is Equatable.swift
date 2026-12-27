public import Cardinal
public import Ordinal

extension Finite::Finite.Enumerable
where Self: CaseIterable, AllCases: RandomAccessCollection, AllCases.Index == Int, Self: Equatable {

    @inlinable
    public static var count: Cardinal::Cardinal {
        Cardinal::Cardinal(UInt(Self.allCases.count))
    }

    @inlinable
    public var ordinal: Ordinal::Ordinal {
        let cases: AllCases = Self.allCases
        var position = Ordinal::Ordinal.zero
        for value in cases {
            if value == self { return position }
            position = position.successor.saturating()
        }
        preconditionFailure("Every value is contained in allCases")
    }

    @inlinable
    public init(_unchecked: Void, ordinal: Ordinal::Ordinal) {
        let cases = Self.allCases
        self = cases[cases.index(cases.startIndex, offsetBy: Int(ordinal.rawValue))]
    }
}
