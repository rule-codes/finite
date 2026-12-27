#if Tagged
    import Tagged
    import Testing

    @testable import Finite

    private enum Vacant: CaseIterable, Equatable, Finite.Enumerable {}

    extension Finite::Finite {
        @Suite
        struct `Tagged finite ordinals name their first and last position` {
            enum Domain {}

            @Test
            func `first is position zero`() {
                #expect(Tagged<Domain, Finite.Ordinal<8>>.first?.underlying.position.rawValue == 0)
            }

            @Test
            func `last is the final position of the domain`() {
                #expect(Tagged<Domain, Finite.Ordinal<8>>.last?.underlying.position.rawValue == 7)
                #expect(Tagged<Domain, Finite.Ordinal<1>>.last == Tagged<Domain, Finite.Ordinal<1>>.first)
            }

            @Test
            func `an empty domain has no first and no last position`() {
                #expect(Tagged<Domain, Vacant>.first == nil)
                #expect(Tagged<Domain, Vacant>.last == nil)
            }
        }
    }
#endif
