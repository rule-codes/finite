import Finite
import Standard_Library_Extensions_Test_Support
import Testing

@Suite struct `Finite.Cardinality Tests` {

    @Test func `Products and sums are exact up to the largest count`() {
        #expect(Finite.Cardinality.product([]) == 1)
        #expect(Finite.Cardinality.product([3, 4]) == 12)
        #expect(Finite.Cardinality.product([UInt.max, 1]) == UInt.max)
        #expect(Finite.Cardinality.product([UInt.max, UInt.max, 0]) == 0)
        #expect(Finite.Cardinality.sum([]) == 0)
        #expect(Finite.Cardinality.sum([UInt.max - 1, 1]) == UInt.max)
    }

    @Test func `The exact forms have no value past the largest count`() {
        #expect(Finite.Cardinality.product(exactly: [UInt.max, 2]) == nil)
        #expect(Finite.Cardinality.product(exactly: [2, 3, 7]) == 42)
        #expect(Finite.Cardinality.sum(exactly: [UInt.max, 1]) == nil)
        #expect(Finite.Cardinality.sum(exactly: [2, 3, 7]) == 12)
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test(.hang) func `A product past the largest count stops`() async {
            await #expect(processExitsWith: .failure) {
                print(Finite.Cardinality.product([UInt.max, 2]))
            }
        }

        @Test(.hang) func `A sum past the largest count stops`() async {
            await #expect(processExitsWith: .failure) {
                print(Finite.Cardinality.sum([UInt.max, 1]))
            }
        }
    #endif
}
