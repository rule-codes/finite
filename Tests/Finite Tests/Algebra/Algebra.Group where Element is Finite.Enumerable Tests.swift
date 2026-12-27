#if Algebra
    import Algebra
    import Finite
    import Ordinal
    import Testing

    private struct Huge: Finite.Enumerable, Equatable {
        static var count: Cardinal { Cardinal(UInt.max) }
        let ordinal: Ordinal
        init(_unchecked: Void, ordinal: Ordinal) { self.ordinal = ordinal }
    }

    private enum Vacant: CaseIterable, Equatable, Finite.Enumerable {}

    extension Finite::Finite {
        @Suite
        struct `Algebra.Group where Element is Finite.Enumerable Tests` {

            @Test
            func `the cyclic group of the largest domain combines without overflow`() throws {
                let group = try #require(Algebra.Group<Huge>.cyclic)
                let last = Huge(_unchecked: (), ordinal: Ordinal::Ordinal(UInt.max - 1))
                #expect(group(last, last) == Huge(_unchecked: (), ordinal: Ordinal::Ordinal(UInt.max - 2)))
            }

            @Test
            func `an empty domain has no identity and so no cyclic group`() {
                #expect(Algebra.Group<Vacant>.cyclic == nil)
            }

            @Test
            func `the cyclic group adds positions modulo the count and inverts every value`() throws {
                let group = try #require(Algebra.Group<Finite.Ordinal<5>>.cyclic)
                let values = Array(Finite.Ordinal<5>.allCases)
                #expect(group.identity == values[0])
                for lhs in 0..<5 {
                    for rhs in 0..<5 {
                        #expect(group(values[lhs], values[rhs]) == values[(lhs + rhs) % 5])
                    }
                    #expect(group.inverting(values[lhs]) == values[(5 - lhs) % 5])
                }
            }
        }
    }
#endif
