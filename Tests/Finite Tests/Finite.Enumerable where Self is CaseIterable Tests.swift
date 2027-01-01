import Cardinal
import Finite
import Ordinal
import Standard_Library_Extensions_Test_Support
import Testing

private struct Tail: CaseIterable, Equatable, Finite.Enumerable {
    let value: Int
    static var allCases: ArraySlice<Tail> { [Tail(value: 0), Tail(value: 1), Tail(value: 2)][1...] }
}

private enum Listed: CaseIterable, Equatable, Finite.Enumerable {
    case known
    case omitted
    static var allCases: [Listed] { [.known] }
}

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

        @Test
        func `a slice of cases is positioned from its own start`() {
            #expect(Tail.count == 2)
            #expect(Tail.allCases.map(\.ordinal) == [0, 1])
            #expect(Tail(0) == Tail(value: 1))
            #expect(Tail(1) == Tail(value: 2))
        }

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.hang)
            func `a value that its cases omit has no position`() async {
                await #expect(processExitsWith: .failure) {
                    print(Listed.omitted.ordinal)
                }
            }

            @Test(.hang, arguments: [UInt(3), UInt(Int.max) + 1])
            func `the unchecked construction stops past the last case`(position: UInt) async {
                await #expect(processExitsWith: .failure) { [position = position as UInt] in
                    print(Suit(_unchecked: (), ordinal: Ordinal::Ordinal(position)))
                }
            }
        #endif
    }
}
