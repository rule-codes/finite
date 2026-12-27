#if Tagged
    import Cardinal
    import Index
    import Ordinal
    import Tagged
    import Testing

    @testable import Finite

    extension Finite::Finite {
        @Suite
        struct `Bounded ordinals expose their positions and domain limits` {
            @Test(arguments: [0, 1, 2])
            func `The position view preserves the supplied integer`(value: Int) {
                let ordinal: Finite.Ordinal<5> = Finite.Ordinal(exactly: value)!
                #expect(ordinal.position.rawValue == UInt(value))
            }

            @Test(arguments: [0, 1, 2])
            func `Repeated integer construction preserves the same bounded position`(value: Int) {
                let ordinal: Finite.Ordinal<5> = Finite.Ordinal(exactly: value)!
                #expect(ordinal == Finite.Ordinal(exactly: value)!)
            }

            @Test
            func `Capacity equals the declared finite bound`() {
                #expect(Finite.Ordinal<3>.capacity() == 3)
                #expect(Finite.Ordinal<10>.capacity() == 10)
                #expect(Finite.Ordinal<1>.capacity() == 1)
                withKnownIssue("Swift integer generic specialization collision: https://github.com/swiftlang/swift/issues/90739", isIntermittent: true) {
                    #expect(Finite.Ordinal<0>.capacity() == 0)
                } when: {
                    !_isDebugAssertConfiguration()
                }
            }

            @Test
            func `The maximum exists only for a nonempty domain`() {
                #expect(Finite.Ordinal<5>.max() == 4)
                #expect(Finite.Ordinal<1>.max() == 0)
                #expect(Finite.Ordinal<0>.max() == nil)
                typealias Negative = Finite.Ordinal<-3>
                let negativeIsNil = Negative.max() == nil
                #expect(negativeIsNil)
            }

            @Test
            func `The literal zero denotes the first position of a nonempty domain`() {
                let zero: Finite.Ordinal<5> = 0
                #expect(zero.underlying == .zero)
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Adjacent bounded ordinals stop at their domain endpoints` {
            @Test
            func `successor returns next value`() {
                let ordinal: Finite.Ordinal<5> = 2
                let next = ordinal.successor()
                #expect(next == 3)
            }

            @Test
            func `successor returns nil at max`() {
                let ordinal: Finite.Ordinal<5> = 4
                let next = ordinal.successor()
                #expect(next == nil)
            }

            @Test
            func `predecessor returns previous value`() {
                let ordinal: Finite.Ordinal<5> = 2
                let previous = ordinal.predecessor()
                #expect(previous == 1)
            }

            @Test
            func `predecessor returns nil at zero`() {
                let ordinal: Finite.Ordinal<5> = 0
                let previous = ordinal.predecessor()
                #expect(previous == nil)
            }

            @Test
            func `Successive ordinals visit the entire domain in order`() {
                var ordinal: Finite.Ordinal<4> = 0
                var values: [Finite.Ordinal<4>] = [ordinal]
                while let next = ordinal.successor() {
                    ordinal = next
                    values.append(ordinal)
                }
                #expect(values == [0, 1, 2, 3])
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Bounded ordinal distances and offsets preserve positions` {
            @Test
            func `distance to calculates signed distance`() {
                let a: Finite.Ordinal<10> = 2
                let b: Finite.Ordinal<10> = 7
                #expect(a.distance(to: b) == 5)
                #expect(b.distance(to: a) == -5)
            }

            @Test
            func `offset returns shifted ordinal`() {
                let ordinal: Finite.Ordinal<10> = 5
                #expect(ordinal.offset(by: Difference(2)) == 7)
                #expect(ordinal.offset(by: Difference(-3)) == 2)
            }

            @Test
            func `offset returns nil when out of bounds`() {
                let ordinal: Finite.Ordinal<10> = 5
                #expect(ordinal.offset(by: Difference(10)) == nil)
                #expect(ordinal.offset(by: Difference(-6)) == nil)
            }

            @Test
            func `clamped offsetBy stays within bounds`() {
                let ordinal: Finite.Ordinal<10> = 5
                #expect(ordinal.clamped(offsetBy: Difference(100)) == 9)
                #expect(ordinal.clamped(offsetBy: Difference(-100)) == 0)
                #expect(ordinal.clamped(offsetBy: Difference(2)) == 7)
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Ordinal complements reflect their finite domains` {
            @Test
            func `complement mirrors position`() {
                #expect(Finite.Ordinal<4>.init(_unchecked: Ordinal::Ordinal(UInt(0))).complement() == 3)
                #expect(Finite.Ordinal<4>.init(_unchecked: Ordinal::Ordinal(UInt(1))).complement() == 2)
                #expect(Finite.Ordinal<4>.init(_unchecked: Ordinal::Ordinal(UInt(2))).complement() == 1)
                #expect(Finite.Ordinal<4>.init(_unchecked: Ordinal::Ordinal(UInt(3))).complement() == 0)
            }

            @Test
            func `complement reflects the endpoints of a wide domain`() {
                let first: Finite.Ordinal<1_000_000_007> = 0
                #expect(first.complement().underlying.rawValue == 1_000_000_006)
                #expect(first.complement().complement() == first)
            }

            @Test
            func `complement is involution`() {
                for i in (0..<5) {
                    let ordinal = Finite.Ordinal<5>(exactly: i)!
                    #expect(ordinal.complement().complement() == ordinal)
                }
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Product coordinates preserve bounded ordinal positions` {
            @Test
            func `decomposed extracts row and column`() {
                let index: Finite.Ordinal<12> = 7
                let result: (Finite.Ordinal<3>, Finite.Ordinal<4>)? = index.decomposed()
                #expect(result?.0 == 1)
                #expect(result?.1 == 3)
            }

            @Test
            func `a single column leaves the position as the row`() {
                let index: Finite.Ordinal<12> = 7
                let result: (Finite.Ordinal<12>, Finite.Ordinal<1>)? = index.decomposed()
                #expect(result?.0 == 7)
                #expect(result?.1 == 0)
            }

            @Test
            func `decomposed returns nil for mismatched dimensions`() {
                let index: Finite.Ordinal<12> = 7
                let result: (Finite.Ordinal<5>, Finite.Ordinal<5>)? = index.decomposed()
                #expect(result == nil)
            }

            @Test
            func `composed from row and column combines correctly`() {
                let row: Finite.Ordinal<3> = 1
                let column: Finite.Ordinal<4> = 3
                let index: Finite.Ordinal<12>? = .composed(row: row, column: column)
                #expect(index == 7)
            }

            @Test
            func `composed returns nil for mismatched dimensions`() {
                let row: Finite.Ordinal<3> = 1
                let column: Finite.Ordinal<4> = 3
                let index: Finite.Ordinal<10>? = .composed(row: row, column: column)
                #expect(index == nil)
            }

            @Test
            func `decomposed and composed are inverses`() {
                for i in (0..<12) {
                    let index: Finite.Ordinal<12> = Finite.Ordinal(exactly: i)!
                    let (row, column): (Finite.Ordinal<3>, Finite.Ordinal<4>) = index.decomposed()!
                    let reconstructed: Finite.Ordinal<12> = .composed(row: row, column: column)!
                    #expect(reconstructed == index)
                }
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Bounded ordinal constructors preserve valid positions` {
            @Test(arguments: [0, 1, 2, 3, 4])
            func `Checked integer construction preserves every valid position`(value: Int) {
                let ordinal: Finite.Ordinal<5>? = Finite.Ordinal(exactly: value)
                #expect(ordinal != nil)
                #expect(ordinal == Finite.Ordinal(exactly: value)!)
            }

            @Test(arguments: [-1, 5, 10, 100])
            func `init from Int with invalid value returns nil`(value: Int) {
                let ordinal: Finite.Ordinal<5>? = Finite.Ordinal(exactly: value)
                #expect(ordinal == nil)
            }

            @Test(arguments: [0, 1, 2])
            func `Checked ordinal construction preserves every valid position`(value: Int) {
                let ordinal: Finite.Ordinal<5>? = Finite.Ordinal(Ordinal::Ordinal(UInt(value)))
                #expect(ordinal != nil)
                #expect(ordinal == Finite.Ordinal(exactly: value)!)
            }

            @Test(arguments: [0, 1, 2])
            func `The compatibility initializer preserves each valid position`(value: Int) {
                let ordinal: Finite.Ordinal<5> = Finite.Ordinal(_unchecked: (), position: value)
                #expect(ordinal == Finite.Ordinal(exactly: value)!)
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Bounded ordinal conversions preserve their destination domains` {
            @Test
            func `projected converts to a larger domain`() {
                let ord2: Finite.Ordinal<2> = 0
                let ord5: Finite.Ordinal<5>? = ord2.projected()
                #expect(ord5 == 0)
            }

            @Test(arguments: [0, 1])
            func `projected into a larger domain preserves value`(value: Int) {
                let ord2: Finite.Ordinal<2> = Finite.Ordinal(exactly: value)!
                let ord10: Finite.Ordinal<10>? = ord2.projected()
                #expect(ord10 == Finite.Ordinal(exactly: value)!)
            }

            @Test
            func `projected converts to smaller domain when valid`() {
                let ord10: Finite.Ordinal<10> = 2
                let ord5: Finite.Ordinal<5>? = ord10.projected()
                #expect(ord5 == 2)
            }

            @Test
            func `projected returns nil when value too large`() {
                let ord10: Finite.Ordinal<10> = 7
                let ord5: Finite.Ordinal<5>? = ord10.projected()
                #expect(ord5 == nil)
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Bounded ordinal conformances preserve value semantics` {
            @Test
            func `Equality distinguishes bounded ordinal positions`() {
                let ord1: Finite.Ordinal<5> = 2
                let ord2: Finite.Ordinal<5> = 2
                let ord3: Finite.Ordinal<5> = 3
                #expect(ord1 == ord2)
                #expect(ord1 != ord3)
            }

            @Test
            func `Hashable produces unique hashes`() {
                let set: Set<Finite.Ordinal<5>> = [0, 1, 0]
                #expect(set.count == 2)
            }

            @Test
            func `Bounded ordinals are ordered by their positions`() {
                let ord1: Finite.Ordinal<5> = 1
                let ord2: Finite.Ordinal<5> = 3
                #expect(ord1 < ord2)
                #expect(ord2 > ord1)
            }

            @Test
            func `A bounded ordinal can be used as a Sendable value`() {
                let ordinal: Finite.Ordinal<5> = 2
                let _: any Sendable = ordinal
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Bounded ordinals retain their nominal representation` {
            @Test
            func `A bounded ordinal has a distinct nominal type`() {
                let ordinal: Finite.Ordinal<5> = 0
                #expect(
                    ObjectIdentifier(type(of: ordinal))
                        != ObjectIdentifier(Tagged<Finite.Bound<5>, Ordinal::Ordinal>.self)
                )
            }

            @Test
            func `underlying is Ordinal`() {
                let ordinal: Finite.Ordinal<5> = 3
                let raw: Ordinal::Ordinal = ordinal.underlying
                #expect(raw == 3)
            }

            @Test
            func `The position view preserves the stored ordinal`() {
                let ordinal: Finite.Ordinal<5> = 3
                let position: Ordinal::Ordinal = ordinal.position
                #expect(position == 3)
            }
        }
    }

#endif
