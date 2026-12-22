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

        let cases = Self.allCases
        guard let index = cases.firstIndex(of: self) else {
            preconditionFailure("Every value is contained in allCases")
        }
        return Ordinal::Ordinal(UInt(cases.distance(from: cases.startIndex, to: index)))
    }

    @inlinable
    public init(_unchecked: Void, ordinal: Ordinal::Ordinal) {
        let cases = Self.allCases
        self = cases[cases.index(cases.startIndex, offsetBy: Int(ordinal.rawValue))]
    }
}
