#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Finite
    import Testing

    extension Allocations {
        enum Suit: CaseIterable, Finite.Enumerable { case club, diamond, heart, spade }

        static let three = Finite.Ordinal<6>(exactly: 3)!
        static let four = Finite.Ordinal<6>(exactly: 4)!
        static let suits = Finite.Enumeration<Suit>()

        static func next() -> Suit? {
            var iterator = Self.suits.makeIterator()
            return iterator.next()
        }

        @Test
        func `Finite::Finite.Ordinal.composed(row:column:)`() {
            Self.record("Finite::Finite.Ordinal.composed(row:column:)", expected: 0) {
                Benchmark.consume(Finite.Ordinal<6>.composed(row: Finite.Ordinal<2>(exactly: 1)!, column: Finite.Ordinal<3>(exactly: 2)!))
            }
        }

        @Test
        func `Finite::Finite.Ordinal.decomposed()`() {
            Self.record("Finite::Finite.Ordinal.decomposed()", expected: 0) { Benchmark.consume(Self.three.decomposed() as (row: Finite.Ordinal<2>, column: Finite.Ordinal<3>)?) }
        }

        @Test
        func `Finite::Finite.Ordinal.projected()`() {
            Self.record("Finite::Finite.Ordinal.projected()", expected: 0) { Benchmark.consume(Self.three.projected() as Finite.Ordinal<4>?) }
        }

        @Test
        func `Finite::Finite.Enumerable.count`() {
            Self.record("Finite::Finite.Enumerable.count", expected: 0) { Benchmark.consume(Self.Suit.count) }
        }

        @Test
        func `Finite::Finite.Enumerable.init(_unchecked:ordinal:)`() {
            Self.record("Finite::Finite.Enumerable.init(_unchecked:ordinal:)", expected: 0) { Benchmark.consume(Self.Suit(_unchecked: (), ordinal: Ordinal(UInt(1)))) }
        }

        @Test
        func `Finite::Finite.Enumerable.ordinal`() {
            Self.record("Finite::Finite.Enumerable.ordinal", expected: 0) { Benchmark.consume(Self.Suit.spade.ordinal) }
        }

        @Test
        func `Finite.Bound.init()`() {
            Self.record("Finite.Bound.init()", expected: 0) { Benchmark.consume(Finite.Bound<6>()) }
        }

        @Test
        func `Finite::Finite.Bound.capacity`() {
            Self.record("Finite::Finite.Bound.capacity", expected: 0) { Benchmark.consume(Finite.Bound<6>.capacity) }
        }

        @Test
        func `Finite::Finite.Ordinal.<(_:_:)`() {
            Self.record("Finite::Finite.Ordinal.<(_:_:)", expected: 0) { Benchmark.consume(Self.three < Self.four) }
        }

        @Test
        func `Finite::Finite.Ordinal.capacity()`() {
            Self.record("Finite::Finite.Ordinal.capacity()", expected: 0) { Benchmark.consume(Finite.Ordinal<6>.capacity()) }
        }

        @Test
        func `Finite::Finite.Ordinal.clamped(offsetBy:)`() {
            Self.record("Finite::Finite.Ordinal.clamped(offsetBy:)", expected: 0) { Benchmark.consume(Self.three.clamped(offsetBy: 9)) }
        }

        @Test
        func `Finite::Finite.Ordinal.complement()`() {
            Self.record("Finite::Finite.Ordinal.complement()", expected: 0) { Benchmark.consume(Self.three.complement()) }
        }

        @Test
        func `Finite::Finite.Ordinal.count`() {
            Self.record("Finite::Finite.Ordinal.count", expected: 0) { Benchmark.consume(Finite.Ordinal<6>.count) }
        }

        @Test
        func `Finite::Finite.Ordinal.description`() {
            Self.record("Finite::Finite.Ordinal.description", expected: 0) { Benchmark.consume(Self.three.description) }
        }

        @Test
        func `Finite::Finite.Ordinal.distance(to:)`() {
            Self.record("Finite::Finite.Ordinal.distance(to:)", expected: 0) { Benchmark.consume(Self.three.distance(to: Self.four)) }
        }

        @Test
        func `Finite::Finite.Ordinal.init(_:)`() {
            Self.record("Finite::Finite.Ordinal.init(_:)", expected: 0) { Benchmark.consume(Finite.Ordinal<6>(Ordinal(UInt(2)))) }
        }

        @Test
        func `Finite::Finite.Ordinal.init(_unchecked:)`() {
            Self.record("Finite::Finite.Ordinal.init(_unchecked:)", expected: 0) { Benchmark.consume(Finite.Ordinal<6>(_unchecked: Ordinal(UInt(2)))) }
        }

        @Test
        func `Finite::Finite.Ordinal.init(_unchecked:ordinal:)`() {
            Self.record("Finite::Finite.Ordinal.init(_unchecked:ordinal:)", expected: 0) { Benchmark.consume(Finite.Ordinal<6>(_unchecked: (), ordinal: Ordinal(UInt(2)))) }
        }

        @Test
        func `Finite::Finite.Ordinal.init(exactly:)`() {
            Self.record("Finite::Finite.Ordinal.init(exactly:)", expected: 0) { Benchmark.consume(Finite.Ordinal<6>(exactly: 5)) }
        }

        @Test
        func `Finite::Finite.Ordinal.max()`() {
            Self.record("Finite::Finite.Ordinal.max()", expected: 0) { Benchmark.consume(Finite.Ordinal<6>.max()) }
        }

        @Test
        func `Finite::Finite.Ordinal.max(_:_:)`() {
            Self.record("Finite::Finite.Ordinal.max(_:_:)", expected: 0) { Benchmark.consume(Finite.Ordinal<6>.max(Self.three, Self.four)) }
        }

        @Test
        func `Finite::Finite.Ordinal.min(_:_:)`() {
            Self.record("Finite::Finite.Ordinal.min(_:_:)", expected: 0) { Benchmark.consume(Finite.Ordinal<6>.min(Self.three, Self.four)) }
        }

        @Test
        func `Finite::Finite.Ordinal.offset(by:)`() {
            Self.record("Finite::Finite.Ordinal.offset(by:)", expected: 0) { Benchmark.consume(Self.three.offset(by: 2)) }
        }

        @Test
        func `Finite::Finite.Ordinal.ordinal`() {
            Self.record("Finite::Finite.Ordinal.ordinal", expected: 0) { Benchmark.consume(Self.three.ordinal) }
        }

        @Test
        func `Finite::Finite.Ordinal.position`() {
            Self.record("Finite::Finite.Ordinal.position", expected: 0) { Benchmark.consume(Self.three.position) }
        }

        @Test
        func `Finite::Finite.Ordinal.predecessor()`() {
            Self.record("Finite::Finite.Ordinal.predecessor()", expected: 0) { Benchmark.consume(Self.three.predecessor()) }
        }

        @Test
        func `Finite::Finite.Ordinal.successor()`() {
            Self.record("Finite::Finite.Ordinal.successor()", expected: 0) { Benchmark.consume(Self.three.successor()) }
        }

        @Test
        func `Finite::Finite.Enumeration.distance(from:to:)`() {
            Self.record("Finite::Finite.Enumeration.distance(from:to:)", expected: 0) { Benchmark.consume(Self.suits.distance(from: Self.suits.startIndex, to: Self.suits.endIndex)) }
        }

        @Test
        func `Finite::Finite.Enumeration.index(_:offsetBy:)`() {
            Self.record("Finite::Finite.Enumeration.index(_:offsetBy:)", expected: 0) { Benchmark.consume(Self.suits.index(Self.suits.startIndex, offsetBy: 2)) }
        }

        @Test
        func `Finite::Finite.Enumeration.index(_:offsetBy:limitedBy:)`() {
            Self.record("Finite::Finite.Enumeration.index(_:offsetBy:limitedBy:)", expected: 0) {
                Benchmark.consume(Self.suits.index(Self.suits.startIndex, offsetBy: 2, limitedBy: Self.suits.endIndex))
            }
        }

        @Test
        func `Finite::Finite.Enumeration.index(after:)`() {
            Self.record("Finite::Finite.Enumeration.index(after:)", expected: 0) { Benchmark.consume(Self.suits.index(after: Self.suits.startIndex)) }
        }

        @Test
        func `Finite::Finite.Enumeration.index(before:)`() {
            Self.record("Finite::Finite.Enumeration.index(before:)", expected: 0) { Benchmark.consume(Self.suits.index(before: Self.suits.endIndex)) }
        }

        @Test
        func `Finite::Finite.Enumeration.subscript(_:)`() {
            Self.record("Finite::Finite.Enumeration.subscript(_:)", expected: 0) { Benchmark.consume(Self.suits[Self.suits.startIndex]) }
        }

        @Test
        func `Bool.init(_unchecked:ordinal:)`() {
            Self.record("Bool.init(_unchecked:ordinal:)", expected: 0) { Benchmark.consume(Bool(_unchecked: (), ordinal: Ordinal(UInt(1)))) }
        }

        @Test
        func `Optional.init(_unchecked:ordinal:)`() {
            Self.record("Optional.init(_unchecked:ordinal:)", expected: 0) { Benchmark.consume(Bool?(_unchecked: (), ordinal: Ordinal(UInt(2)))) }
        }

        @Test
        func `Finite::Finite.Enumerable.init(_:)`() {
            Self.record("Finite::Finite.Enumerable.init(_:)", expected: 0) { Benchmark.consume(Self.Suit(Ordinal(UInt(2)))) }
        }

        @Test
        func `Finite::Finite.Enumeration.element(at:)`() {
            Self.record("Finite::Finite.Enumeration.element(at:)", expected: 0) { Benchmark.consume(Self.suits.element(at: Ordinal(UInt(2)))) }
        }

        @Test
        func `Finite::Finite.Enumeration.count`() {
            Self.record("Finite::Finite.Enumeration.count", expected: 0) { Benchmark.consume(Self.suits.count) }
        }

        @Test
        func `Finite::Finite.Enumeration.endIndex`() {
            Self.record("Finite::Finite.Enumeration.endIndex", expected: 0) { Benchmark.consume(Self.suits.endIndex) }
        }

        @Test
        func `Finite::Finite.Enumeration.startIndex`() {
            Self.record("Finite::Finite.Enumeration.startIndex", expected: 0) { Benchmark.consume(Self.suits.startIndex) }
        }

        @Test
        func `Finite::Finite.Enumeration.makeIterator()`() {
            Self.record("Finite::Finite.Enumeration.makeIterator()", expected: 0) { Benchmark.consume(Self.suits.makeIterator()) }
        }

        @Test
        func `Finite::Finite.Enumeration.Iterator.next()`() {
            Self.record("Finite::Finite.Enumeration.Iterator.next()", expected: 0) { Benchmark.consume(Self.next()) }
        }

        static let taggedBounded = Tagged<Suit, Finite.Ordinal<6>>(_unchecked: Self.three)
        static let taggedOrdinal = Tagged<Suit, Ordinal>(_unchecked: Ordinal(UInt(3)))

        @Test
        func `Tagged::Tagged.init(_:)`() {
            Self.record("Tagged::Tagged.init(_:)", expected: 0) { Benchmark.consume(Tagged<Suit, Ordinal>(Self.taggedBounded)) }
        }

        @Test
        func `Tagged::Tagged.bounded()`() {
            Self.record("Tagged::Tagged.bounded()", expected: 0) {
                Benchmark.consume(Self.taggedOrdinal.bounded() as Tagged<Suit, Finite.Ordinal<6>>?)
            }
        }

        @Test
        func `Tagged::Tagged.first`() {
            Self.record("Tagged::Tagged.first", expected: 0) { Benchmark.consume(Tagged<Suit, Finite.Ordinal<6>>.first?.underlying) }
        }

        @Test
        func `Tagged::Tagged.last`() {
            Self.record("Tagged::Tagged.last", expected: 0) { Benchmark.consume(Tagged<Suit, Finite.Ordinal<6>>.last?.underlying) }
        }

        static let elements: InlineArray<6, Int> = [1, 2, 3, 4, 5, 6]

        @Test
        func `Swift.InlineArray.subscript(_:)`() {
            Self.record("Swift.InlineArray.subscript(_:)", expected: 0) { Benchmark.consume(Self.elements[Self.three]) }
        }

        @Test
        func `Algebra.Group.cyclic`() {
            Self.record("Algebra.Group.cyclic", expected: 0) { Benchmark.consume(Algebra.Group<Suit>.cyclic) }
        }
    }
#endif
