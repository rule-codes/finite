import Finite
import Standard_Library_Extensions_Test_Support
import Testing

extension Finite::Finite {
    @Suite
    struct `Bounded ordinal conversions preserve the destination domain` {
        @Test(arguments: [0, 1, 2])
        func `Projection preserves every source value in equal and larger domains`(position: Int) {
            let source = Finite.Ordinal<3>(exactly: position)!
            let same: Finite.Ordinal<3>? = source.projected()
            let larger: Finite.Ordinal<8>? = source.projected()
            #expect(same?.underlying.rawValue == UInt(position))
            #expect(larger?.underlying.rawValue == UInt(position))
            let restored: Finite.Ordinal<3>? = larger?.projected()
            #expect(restored == source)
        }

        @Test
        func `Projection into a smaller domain returns no ordinal past its end`() {
            let fits: Finite.Ordinal<3>? = Finite.Ordinal<5>(exactly: 2)?.projected()
            let outside: Finite.Ordinal<3>? = Finite.Ordinal<5>(exactly: 3)?.projected()
            #expect(fits?.underlying == 2)
            #expect(outside == nil)
        }

        @Test(.hang)
        func `The compatibility initializer rejects an invalid conversion source`() async {
            await #expect(processExitsWith: .failure) {
                let source = Finite.Ordinal<3>.init(_unchecked: Ordinal::Ordinal(UInt(3)))
                print(source.underlying.rawValue)
            }
        }

        @Test
        func `Projection selects exactly the destination prefix of the source domain`() {
            for position in (0..<8) {
                let source = Finite.Ordinal<8>(exactly: position)!
                let result: Finite.Ordinal<3>? = source.projected()
                #expect(result?.underlying.rawValue == (position < 3 ? UInt(position) : nil))
                let empty: Finite.Ordinal<0>? = source.projected()
                #expect(empty == nil)
            }
        }

        @Test(.hang)
        func `Projection into a negative bound returns no ordinal`() async {
            await #expect(processExitsWith: .success) {
                let source = Finite.Ordinal<3>(exactly: 1)!
                typealias Negative = Finite.Ordinal<-3>
                let resultIsNil = (source.projected() as Negative?) == nil
                precondition(resultIsNil)
            }
        }
    }
}
