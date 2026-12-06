#if Tagged
    import Cardinal
    import Index
    import Ordinal
    import Tagged
    import Testing

    @testable import Finite

    extension Finite::Finite {
        @Suite
        struct `Finite enumeration preserves counts and ordinal construction` {

            @Test
            func `count returns correct count`() {
                #expect(Finite.Ordinal<5>.count == 5)
                #expect(Finite.Ordinal<10>.count == 10)
            }

            @Test(arguments: [0, 1, 2])
            func `ordinal returns valid index`(index: Int) {
                let ordinal = Finite.Ordinal<5>(exactly: index)!
                let ord = ordinal.ordinal
                #expect(ord >= 0)
                #expect(ord < Finite.Ordinal<5>.count)
            }

            @Test(arguments: [0, 1, 2, 3, 4])
            func `init __unchecked creates correct value`(index: Int) {
                let ordinal = Finite.Ordinal<5>(_unchecked: (), position: index)
                #expect(ordinal == Finite.Ordinal(exactly: index)!)
            }

            @Test(arguments: [0, 1, 2, 3, 4])
            func `Reconstructing a bounded ordinal preserves its position`(index: Int) {
                let ordinal = Finite.Ordinal<5>(_unchecked: (), position: index)
                let ord = ordinal.ordinal
                let reconstructed = Finite.Ordinal<5>(_unchecked: (), ordinal: ord)
                #expect(reconstructed == ordinal)
            }

            @Test
            func `allCases returns Enumeration`() {
                let allCases = Finite.Ordinal<5>.allCases
                #expect(allCases.count == 5)
            }

            @Test(arguments: [0, 1, 2])
            func `failable init returns value for valid index`(index: Int) {
                let ordinal: Finite.Ordinal<3>? = Finite.Ordinal(exactly: index)
                #expect(ordinal != nil)
            }

            @Test(arguments: [-1, 3, 10, 100])
            func `failable init returns nil for invalid index`(index: Int) {
                let invalid: Finite.Ordinal<3>? = Finite.Ordinal(exactly: index)
                #expect(invalid == nil)
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Bounded ordinals enumerate their complete domains` {
            @Test
            func `Ordinal conforms to Enumerable`() {
                let ordinal: Finite.Ordinal<5> = 2
                #expect(ordinal.ordinal == 2)
                #expect(Finite.Ordinal<5>.count == 5)
            }

            @Test(arguments: [0, 1, 2, 3, 4])
            func `Each enumerated ordinal matches its array position`(expectedIndex: Int) {
                let allCases = Array(Finite.Ordinal<5>.allCases)
                #expect(allCases[expectedIndex] == Finite.Ordinal(exactly: expectedIndex)!)
            }

            @Test
            func `Ordinal Enumeration is RandomAccessCollection`() {
                let enumeration = Finite.Ordinal<10>.allCases
                #expect(enumeration.count == 10)
                #expect(enumeration.startIndex == .zero)
                #expect(enumeration.endIndex == 10)
            }
        }
    }

#endif
