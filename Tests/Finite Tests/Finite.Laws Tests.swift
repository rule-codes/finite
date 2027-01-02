import Cardinal
import Finite
import Finite_Test_Support
import Testing

private enum Suit: Finite::Finite.Enumerable {
    case clubs, diamonds, hearts, spades

    static var count: Cardinal { 4 }

    var ordinal: Ordinal {
        switch self {
        case .clubs: 0
        case .diamonds: 1
        case .hearts: 2
        case .spades: 3
        }
    }

    init(_unchecked: Void, ordinal: Ordinal) {
        self =
            switch ordinal {
            case 0: .clubs
            case 1: .diamonds
            case 2: .hearts
            default: .spades
            }
    }
}

extension Finite::Finite.Laws {
    @Suite struct Unit {

        @Test
        func `A bound's capacity is its number`() {
            let keeps = Finite::Finite.Laws.holding(Finite::Finite.Bound<4>.self, 4)
            #expect(keeps)
        }

        @Test
        func `Each ordinal below the count names one value and no other ordinal names any`() {
            let suits = Finite::Finite.Laws.enumerating(Suit.self)
            let booleans = Finite::Finite.Laws.enumerating(Bool.self)
            #expect(suits)
            #expect(booleans)
        }
    }
}
