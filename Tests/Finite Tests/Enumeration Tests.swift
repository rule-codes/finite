#if Tagged
    import Cardinal
    import Index
    import Ordinal
    import Tagged
    import Testing

    @testable import Finite

    extension Finite::Finite {
        @Suite
        struct `Finite enumeration satisfies collection index operations` {
            @Test
            func `startIndex is zero`() {
                let enumeration = Finite.Ordinal<5>.allCases
                #expect(enumeration.startIndex == .zero)
            }

            @Test
            func `endIndex equals count`() {
                let enumeration = Finite.Ordinal<7>.allCases
                #expect(enumeration.endIndex == 7)
            }

            @Test
            func `count equals count`() {
                let enumeration = Finite.Ordinal<7>.allCases
                #expect(enumeration.count == 7)
            }

            @Test(arguments: [0, 1, 2, 3])
            func `subscript returns correct element`(index: Int) throws {
                let enumeration = Finite.Ordinal<5>.allCases
                typealias I = Finite.Enumeration<Finite.Ordinal<5>>.Index
                let position: I = .init(_unchecked: try Ordinal::Ordinal(index))
                let element = enumeration[position]
                #expect(element == Finite.Ordinal(exactly: index)!)
            }

            @Test
            func `index after increments by 1`() {
                let enumeration = Finite.Ordinal<10>.allCases
                #expect(enumeration.index(after: enumeration.startIndex) == 1)
                typealias I = Finite.Enumeration<Finite.Ordinal<10>>.Index
                let i5: I = 5
                #expect(enumeration.index(after: i5) == 6)
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Finite enumeration supports traversal in both directions` {
            @Test
            func `index before decrements by 1`() {
                let enumeration = Finite.Ordinal<10>.allCases
                typealias I = Finite.Enumeration<Finite.Ordinal<10>>.Index
                let i5: I = 5
                let i1: I = 1
                #expect(enumeration.index(before: i5) == 4)
                #expect(enumeration.index(before: i1) == 0)
            }

            @Test
            func `Reversed enumeration visits positions in descending order`() {
                let enumeration = Finite.Ordinal<3>.allCases
                let reversed = Array(enumeration.reversed())
                #expect(reversed.count == 3)
                #expect(reversed[0] == 2)
                #expect(reversed[1] == 1)
                #expect(reversed[2] == 0)
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Finite enumeration preserves distances and bounded offsets` {
            @Test
            func `The full index distance equals the domain size`() {
                let enumeration = Finite.Ordinal<10>.allCases
                let distance = enumeration.distance(from: enumeration.startIndex, to: enumeration.endIndex)
                #expect(distance == 10)
            }

            @Test
            func `Index distances equal their positional differences`() {
                let enumeration = Finite.Ordinal<10>.allCases
                typealias I = Finite.Enumeration<Finite.Ordinal<10>>.Index
                let i0: I = 0
                let i1: I = 1
                let i2: I = 2
                let i5: I = 5
                let i8: I = 8
                #expect(enumeration.distance(from: i0, to: i5) == 5)
                #expect(enumeration.distance(from: i2, to: i8) == 6)
                #expect(enumeration.distance(from: i1, to: i1) == 0)
            }

            @Test
            func `Index offsets preserve their signed distances`() {
                let enumeration = Finite.Ordinal<10>.allCases
                typealias I = Finite.Enumeration<Finite.Ordinal<10>>.Index
                let i0: I = 0
                let i3: I = 3
                let i5: I = 5
                #expect(enumeration.index(i0, offsetBy: 5) == 5)
                #expect(enumeration.index(i3, offsetBy: 2) == 5)
                #expect(enumeration.index(i5, offsetBy: -3) == 2)
            }

            @Test
            func `index offsetBy limitedBy succeeds when within limit`() {
                let enumeration = Finite.Ordinal<10>.allCases
                typealias I = Finite.Enumeration<Finite.Ordinal<10>>.Index
                let i0: I = 0
                let i7: I = 7
                let result = enumeration.index(i0, offsetBy: 5, limitedBy: i7)
                #expect(result == 5)
            }

            @Test
            func `index offsetBy limitedBy returns nil when exceeding limit`() {
                let enumeration = Finite.Ordinal<10>.allCases
                typealias I = Finite.Enumeration<Finite.Ordinal<10>>.Index
                let i0: I = 0
                let i5: I = 5
                let result = enumeration.index(i0, offsetBy: 8, limitedBy: i5)
                #expect(result == nil)
            }

            @Test
            func `Backward offsets respect limits in their direction`() {
                let enumeration = Finite.Ordinal<10>.allCases
                typealias I = Finite.Enumeration<Finite.Ordinal<10>>.Index
                let i5: I = 5
                let i1: I = 1
                let i2: I = 2
                let result1 = enumeration.index(i5, offsetBy: -3, limitedBy: i1)
                #expect(result1 == 2)

                let result2 = enumeration.index(i5, offsetBy: -6, limitedBy: i2)
                #expect(result2 == nil)
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Finite iterators visit their domains and stop at the end` {
            @Test
            func `iterator produces all elements in order`() {
                let enumeration = Finite.Ordinal<4>.allCases
                var iterator = enumeration.makeIterator()

                #expect(iterator.next() == 0)
                #expect(iterator.next() == 1)
                #expect(iterator.next() == 2)
                #expect(iterator.next() == 3)
                #expect(iterator.next() == nil)
            }

            @Test
            func `An exhausted iterator continues returning no element`() {
                let enumeration = Finite.Ordinal<5>.allCases
                var iterator = enumeration.makeIterator()

                var count = 0
                while iterator.next() != nil {
                    count += 1
                }
                #expect(count == 5)
                #expect(iterator.next() == nil)
            }

            @Test
            func `A loop visits each bounded ordinal in ascending order`() {
                var values: [Finite.Ordinal<5>] = []
                for ordinal in Finite.Ordinal<5>.allCases {
                    values.append(ordinal)
                }
                #expect(values.count == 5)
                #expect(values[0] == 0)
                #expect(values[4] == 4)
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Element lookup returns values only within the domain` {
            @Test(arguments: [0, 1, 2, 3, 4] as [UInt])
            func `element at returns value for valid index`(index: UInt) {
                let enumeration = Finite.Ordinal<5>.allCases
                let element = enumeration.element(at: Ordinal::Ordinal(index))
                #expect(element != nil)
            }

            @Test(arguments: [5, 10, 100] as [UInt])
            func `element at returns nil for invalid index`(index: UInt) {
                let enumeration = Finite.Ordinal<5>.allCases
                let element = enumeration.element(at: Ordinal::Ordinal(index))
                #expect(element == nil)
            }
        }
    }

    extension Finite::Finite {
        @Suite
        struct `Repeated finite enumeration preserves its values` {
            @Test
            func `Equally bounded enumerations produce the same values`() {
                let enum1 = Finite.Ordinal<3>.allCases
                let enum2 = Finite.Ordinal<3>.allCases

                #expect(Array(enum1) == Array(enum2))
            }

            @Test
            func `multiple iterations produce same sequence`() {
                let enumeration = Finite.Ordinal<5>.allCases
                let array1 = Array(enumeration)
                let array2 = Array(enumeration)
                #expect(array1 == array2)
            }
        }
    }

#endif
