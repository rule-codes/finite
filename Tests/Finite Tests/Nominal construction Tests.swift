import Finite
import Testing

private func construct<E: Finite.Enumerable>(
    _ type: E.Type,
    at ordinal: Ordinal::Ordinal
) -> E {
    E(_unchecked: (), ordinal: ordinal)
}

extension Finite::Finite {
    @Suite
    struct `Nominal bounded ordinals enforce their construction domain` {
        @Test(arguments: [Int.min, -1, 0, 1, 2, 3, Int.max])
        func `Checked integer construction accepts exactly the declared domain`(position: Int) {
            let value = Finite.Ordinal<3>(exactly: position)
            let expected = (0..<3).contains(position) ? UInt(position) : nil
            #expect(value?.underlying.rawValue == expected)
        }

        @Test(arguments: [UInt(0), 1, 2, 3, UInt(Int.max), UInt.max])
        func `Checked ordinal construction rejects positions without signed narrowing`(position: UInt) {
            let value = Finite.Ordinal<3>(Ordinal::Ordinal(position))
            #expect(value?.underlying.rawValue == (position < 3 ? position : nil))
        }

        @Test
        func `Empty and negative domains reject checked construction`() {
            let emptyInteger = Finite.Ordinal<0>(exactly: 0)
            withKnownIssue("Swift integer generic specialization collision: https://github.com/swiftlang/swift/issues/90739") {
                #expect(emptyInteger == nil)
            } when: {
                !_isDebugAssertConfiguration()
            } matching: { issue in
                guard case .expectationFailed = issue.kind else { return false }
                return issue.description == "Expectation failed: emptyInteger == nil (error)"
                    && emptyInteger?.underlying.rawValue == 0
            }
            #expect(Finite.Ordinal<0>(Ordinal::Ordinal.zero) == nil)
            typealias Negative = Finite.Ordinal<-3>
            let negativeIntegerIsNil = Negative(exactly: 0) == nil
            let negativeOrdinalIsNil = Negative(Ordinal::Ordinal.zero) == nil
            #expect(negativeIntegerIsNil)
            #expect(negativeOrdinalIsNil)
        }

        @Test(arguments: [0, 1, 2])
        func `Every retained constructor preserves valid positions`(position: Int) {
            let expected = Ordinal::Ordinal(UInt(position))
            let checked = Finite.Ordinal<3>(exactly: position)!
            let compatibleInteger = Finite.Ordinal<3>(_unchecked: Ordinal::Ordinal(UInt(position)))
            let compatibleOrdinal = Finite.Ordinal<3>(_unchecked: expected)
            let literalInitializer = Finite.Ordinal<3>(integerLiteral: UInt(position))
            let enumerable = construct(Finite.Ordinal<3>.self, at: expected)
            #expect(checked.underlying == expected)
            #expect(compatibleInteger == checked)
            #expect(compatibleOrdinal == checked)
            #expect(literalInitializer == checked)
            #expect(enumerable == checked)
        }

        @Test
        func `Enumeration contains every constructible ordinal exactly once`() {
            let values = Array(Finite.Ordinal<7>.allCases)
            #expect(values.map { $0.underlying.rawValue } == Array(UInt(0)..<7))
            for position in (0..<7) {
                let constructed = Finite.Ordinal<7>(exactly: position)!
                #expect(values.filter { $0 == constructed }.count == 1)
            }
            #expect(Finite.Ordinal<7>(exactly: 7) == nil)
        }

        @Test(
            .timeLimit(.minutes(1)),
            arguments: [
                "integer", "ordinal", "literal", "enumerable", "negativeInteger",
                "wideOrdinal", "wideLiteral", "boundedIndexLiteral",
            ]
        )
        func `Nonfailable public constructors reject positions outside the domain`(
            constructor: String
        ) async {
            await #expect(processExitsWith: .failure) { [constructor = constructor as String] in
                switch constructor {
                case "integer":
                    print(Finite.Ordinal<3>.init(_unchecked: Ordinal::Ordinal(UInt(3))).underlying.rawValue)

                case "ordinal":
                    print(Finite.Ordinal<3>(_unchecked: Ordinal::Ordinal(3)).underlying.rawValue)

                case "literal":
                    let value: Finite.Ordinal<3> = 3
                    print(value.underlying.rawValue)

                case "enumerable":
                    print(construct(Finite.Ordinal<3>.self, at: Ordinal::Ordinal(3)).underlying.rawValue)

                case "negativeInteger":
                    print(Finite.Ordinal<3>(exactly: -1)!.underlying.rawValue)

                case "wideOrdinal":
                    print(Finite.Ordinal<3>(_unchecked: Ordinal::Ordinal(UInt.max)).underlying.rawValue)

                case "wideLiteral":
                    print(Finite.Ordinal<3>(integerLiteral: UInt.max).underlying.rawValue)

                #if Tagged
                    case "boundedIndexLiteral":
                        let value: Index<Int>.Bounded<3> = 3
                        print(value.underlying.underlying.rawValue)
                #endif

                default:
                    preconditionFailure("Unknown constructor")
                }
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `The literal zero requires a nonempty bounded domain`() async {
            let valid: Finite.Ordinal<1> = 0
            #expect(valid.underlying == 0)
            await withKnownIssue("Swift integer generic specialization collision: https://github.com/swiftlang/swift/issues/90739", isIntermittent: true) {
                await #expect(processExitsWith: .failure) {
                    print((0 as Finite.Ordinal<0>).underlying.rawValue)
                }
            } when: {
                !_isDebugAssertConfiguration()
            } matching: { issue in
                guard case .expectationFailed = issue.kind else { return false }
                return issue.description.contains("EXIT_SUCCESS")
            }
        }

        @Test(.timeLimit(.minutes(1)), arguments: ["integer", "ordinal", "literal", "enumerable"])
        func `Nonfailable construction cannot produce an ordinal for a negative domain`(
            constructor: String
        ) async {
            await #expect(processExitsWith: .failure) { [constructor = constructor as String] in
                typealias Negative = Finite.Ordinal<-3>
                switch constructor {
                case "integer":
                    print(Negative(_unchecked: Ordinal::Ordinal(UInt(0))).underlying.rawValue)

                case "ordinal":
                    print(Negative(_unchecked: Ordinal::Ordinal.zero).underlying.rawValue)

                case "literal":
                    print((0 as Negative).underlying.rawValue)

                case "enumerable":
                    print(construct(Negative.self, at: .zero).underlying.rawValue)

                default:
                    preconditionFailure("Unknown constructor")
                }
            }
        }

        #if Tagged
            @Test
            func `Safe scalar conveniences preserve their domain and ordinal views`() {
                let low: Finite.Ordinal<3> = 0
                let high: Finite.Ordinal<3> = 2
                #expect(Finite.Ordinal<3>.min(low, high) == low)
                #expect(Finite.Ordinal<3>.max(low, high) == high)
                #expect(Finite.Ordinal<3>.min(high, low) == low)
                #expect(Finite.Ordinal<3>.max(high, low) == high)
                #expect(high.position == high.ordinal)
                #expect(high.description == "2")
                let count: Finite.Ordinal<3>.Count = .init(Finite.Ordinal<3>.capacity())
                let offset: Finite.Ordinal<3>.Offset = .init(Difference(-1))
                let _: Finite.Ordinal<3>.Domain.Type = Finite.Bound<3>.self
                let underlying: Finite.Ordinal<3>.Underlying = high.underlying
                #expect(count.underlying == 3)
                #expect(offset.underlying == -1)
                #expect(underlying == 2)
            }
        #endif

        #if Tagged
            @Test
            func `Outer index tags retain bounded values through retagging and checked bridges`() {
                struct Domain: ~Copyable, ~Escapable {}
                let ordinal: Finite.Ordinal<3> = 2
                let index: Index<Int>.Bounded<3> = Tagged(_unchecked: ordinal)
                let retagged: Index<Domain>.Bounded<3> = index.retag(Domain.self)
                let widened: Index<Domain> = Index(retagged)
                let mapped: Index<Domain> = retagged.map { $0.underlying }
                let restored: Index<Domain>.Bounded<3>? = widened.bounded()
                #expect(retagged.underlying == ordinal)
                #expect(widened == mapped)
                #expect(restored?.underlying == ordinal)
                let outside: Index<Domain> = .init(Ordinal::Ordinal(3))
                let rejected: Index<Domain>.Bounded<3>? = outside.bounded()
                #expect(rejected == nil)
            }
        #endif
    }
}
