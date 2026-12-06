#if Tagged
    import Cardinal
    import Index
    import Ordinal
    import Tagged
    import Testing

    @testable import Finite

    extension Finite::Finite {
        @Suite
        struct `Bounded indices retain their element tags and nominal domains` {
            @Test
            func `The bounded index alias tags a nominal bounded ordinal`() {
                let finite: Finite.Ordinal<8> = 0
                let idx: Index<Int>.Bounded<8> = Tagged(_unchecked: finite)
                let _: Tagged<Int, Finite.Ordinal<8>> = idx
            }

            @Test
            func `memory layout matches Ordinal`() {
                #expect(MemoryLayout<Index<Int>.Bounded<8>>.size == MemoryLayout<Ordinal::Ordinal>.size)
                #expect(MemoryLayout<Index<Int>.Bounded<8>>.stride == MemoryLayout<Ordinal::Ordinal>.stride)
                #expect(MemoryLayout<Index<Int>.Bounded<8>>.alignment == MemoryLayout<Ordinal::Ordinal>.alignment)
            }

            @Test
            func `memory layout matches unbounded Index`() {
                #expect(MemoryLayout<Index<Int>.Bounded<8>>.size == MemoryLayout<Index<Int>>.size)
                #expect(MemoryLayout<Index<Int>.Bounded<8>>.stride == MemoryLayout<Index<Int>>.stride)
                #expect(MemoryLayout<Index<Int>.Bounded<8>>.alignment == MemoryLayout<Index<Int>>.alignment)
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Bounded index bridges preserve valid positions` {
            @Test(arguments: [0, 1, 2, 3, 7])
            func `narrowing init returns Some for valid indices`(value: Int) {
                let index: Index<Int> = Index(_unchecked: Ordinal::Ordinal(UInt(value)))
                let bounded: Index<Int>.Bounded<8>? = index.bounded()
                #expect(bounded != nil)
            }

            @Test(arguments: [8, 9, 100])
            func `narrowing init returns nil for out-of-bounds`(value: Int) {
                let index: Index<Int> = Index(_unchecked: Ordinal::Ordinal(UInt(value)))
                let bounded: Index<Int>.Bounded<8>? = index.bounded()
                #expect(bounded == nil)
            }

            @Test(arguments: [0, 1, 2, 3, 7])
            func `widening init round-trips correctly`(value: Int) {
                let index: Index<Int> = Index(_unchecked: Ordinal::Ordinal(UInt(value)))
                let bounded: Index<Int>.Bounded<8> = index.bounded()!
                let roundTripped: Index<Int> = .init(bounded)
                #expect(roundTripped == index)
            }

            @Test(arguments: [0, 1, 2, 3, 7])
            func `map underlying produces same result as widening init`(value: Int) {
                let index: Index<Int> = Index(_unchecked: Ordinal::Ordinal(UInt(value)))
                let bounded: Index<Int>.Bounded<8> = index.bounded()!
                let viaInit: Index<Int> = .init(bounded)
                let viaMap = bounded.map { $0.underlying }
                #expect(viaInit == viaMap)
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Bounded index arithmetic preserves its finite domain` {
            @Test
            func `The bounded index exposes its next ordinal`() {
                let finite: Finite.Ordinal<8> = 3
                let bounded: Index<Int>.Bounded<8> = Tagged(_unchecked: finite)
                let next = bounded.underlying.successor()
                #expect(next != nil)
                let expected: Finite.Ordinal<8> = 4
                #expect(next == expected)
            }

            @Test
            func `successor at max returns nil`() {
                let finite: Finite.Ordinal<8> = 7
                let bounded: Index<Int>.Bounded<8> = Tagged(_unchecked: finite)
                let next = bounded.underlying.successor()
                #expect(next == nil)
            }

            @Test
            func `The bounded index exposes its previous ordinal`() {
                let finite: Finite.Ordinal<8> = 3
                let bounded: Index<Int>.Bounded<8> = Tagged(_unchecked: finite)
                let previous = bounded.underlying.predecessor()
                #expect(previous != nil)
                let expected: Finite.Ordinal<8> = 2
                #expect(previous == expected)
            }

            @Test
            func `The bounded index exposes its shifted ordinal`() {
                let finite: Finite.Ordinal<8> = 3
                let bounded: Index<Int>.Bounded<8> = Tagged(_unchecked: finite)
                let offset = bounded.underlying.offset(by: Difference(2))
                let expected: Finite.Ordinal<8> = 5
                #expect(offset == expected)
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Bounded indices respect empty and singleton domains` {
            @Test
            func `narrowing with zero capacity always returns nil`() {
                let index: Index<Int> = Index(_unchecked: .zero)
                let bounded: Index<Int>.Bounded<0>? = index.bounded()
                #expect(bounded == nil)
            }

            @Test
            func `narrowing with capacity 1 accepts only zero`() {
                let zero: Index<Int> = Index(_unchecked: .zero)
                let one: Index<Int> = Index(_unchecked: Ordinal::Ordinal(UInt(1)))
                let zeroBounded: Index<Int>.Bounded<1>? = zero.bounded()
                let oneBounded: Index<Int>.Bounded<1>? = one.bounded()
                #expect(zeroBounded != nil)
                #expect(oneBounded == nil)
            }
        }
    }

#endif
