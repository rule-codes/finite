import Finite
import Testing

extension Finite::Finite {
    @Suite
    struct `Bounded ordinal conversions preserve the destination domain` {
        @Test(arguments: [0, 1, 2])
        func `Injection preserves every source value in equal and larger domains`(position: Int) {
            let source = Finite.Ordinal<3>(exactly: position)!
            let same: Finite.Ordinal<3> = source.injected()
            let larger: Finite.Ordinal<8> = source.injected()
            #expect(same.underlying.rawValue == UInt(position))
            #expect(larger.underlying.rawValue == UInt(position))
            let restored: Finite.Ordinal<3>? = larger.projected()
            #expect(restored == source)
        }

        @Test(.timeLimit(.minutes(1)), arguments: [0, 4])
        func `Injection rejects a smaller destination even when one value would fit`(position: Int) async {
            await #expect(processExitsWith: .failure) { [position = position as Int] in
                let source = Finite.Ordinal<5>(exactly: position)!
                let result: Finite.Ordinal<3> = source.injected()
                print(result.underlying.rawValue)
            }
        }

        @Test(.timeLimit(.minutes(1)))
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

        @Test(.timeLimit(.minutes(1)))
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
