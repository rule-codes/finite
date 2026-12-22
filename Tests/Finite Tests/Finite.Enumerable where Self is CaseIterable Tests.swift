import Cardinal
import Finite
import Ordinal
import Testing

private enum Suit: CaseIterable, Equatable, Finite.Enumerable {
    case clubs
    case diamonds
    case hearts
}

extension Finite::Finite {
    @Suite
    struct `Finite.Enumerable where Self is CaseIterable Tests` {

        @Test
        func `a case iterable type is counted and positioned in the order of its cases`() {
            #expect(Suit.count == 3)
            #expect(Suit.hearts.ordinal == 2)
            #expect(Suit(1) == .diamonds)
            #expect(Suit(3) == nil)
        }
    }
}
