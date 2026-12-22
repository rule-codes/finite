#if Algebra
    import Algebra
    import Finite
    import Testing

    extension Finite::Finite {
        @Suite
        struct `Algebra.Group where Element is Finite.Enumerable Tests` {

            @Test
            func `the cyclic group adds positions modulo the count and inverts every value`() throws {
                let group = Algebra.Group<Finite.Ordinal<5>>.cyclic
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
