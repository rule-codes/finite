import Finite
import Standard_Library_Extensions_Test_Support
import Testing

private struct Nearly: Finite.Enumerable, Equatable {
    static var count: Cardinal { Cardinal(UInt.max - 1) }
    let ordinal: Ordinal
    init(_unchecked: Void, ordinal: Ordinal) { self.ordinal = ordinal }
}

private struct Whole: Finite.Enumerable {
    static var count: Cardinal { Cardinal(UInt.max) }
    let ordinal: Ordinal
    init(_unchecked: Void, ordinal: Ordinal) { self.ordinal = ordinal }
}

@Suite struct `Optional+Finite.Enumerable Tests` {

    @Test func `No value is position zero and each value stands one past its own position`() {
        #expect(Bool?.count == 3)
        #expect(Bool?.none.ordinal == 0)
        #expect(Bool?.some(false).ordinal == 1)
        #expect(Bool?.some(true).ordinal == 2)
        #expect(Bool?.allCases.map { $0 } == [nil, false, true])
    }

    @Test func `The largest wrapped domain that leaves room for no value keeps its last position`() {
        let last = Nearly(_unchecked: (), ordinal: Ordinal(UInt.max - 2))
        #expect(Nearly?.count == Cardinal(UInt.max))
        #expect(Nearly?.some(last).ordinal == Ordinal(UInt.max - 1))
        #expect(Nearly?(_unchecked: (), ordinal: Ordinal(UInt.max - 1)) == .some(last))
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test(.hang) func `A wrapped domain of every position leaves no room for no value`() async {
            await #expect(processExitsWith: .failure) {
                print(Whole?.count)
            }
        }

        @Test(.hang) func `The unchecked construction stops at the first position past the domain`() async {
            await #expect(processExitsWith: .failure) {
                print(Bool?(_unchecked: (), ordinal: 3) as Any)
            }
        }
    #endif
}
