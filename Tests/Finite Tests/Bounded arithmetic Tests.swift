import Finite
import Testing

extension Finite::Finite {
    @Suite
    struct `Bounded ordinals preserve their domains through arithmetic` {
        @Test(.timeLimit(.minutes(1)), arguments: ["offset", "clamp", "decompose", "compose"])
        func `Unrepresentable intermediate arithmetic returns the declared result`(operation: String) async {
            await #expect(processExitsWith: .success) { [operation = operation as String] in
                let value = Finite.Ordinal<2>(exactly: 1)!
                typealias Wide = Finite.Ordinal<4_294_967_296>
                switch operation {
                case "offset":
                    precondition(value.offset(by: Difference(exactly: Int.max)) == nil)

                case "clamp":
                    precondition(value.clamped(offsetBy: Difference(exactly: Int.max)) == value)

                case "decompose":
                    precondition((value.decomposed() as (Wide, Wide)?) == nil)

                case "compose":
                    let result: Finite.Ordinal<2>? = .composed(
                        row: Wide(exactly: 1)!,
                        column: Wide(exactly: 1)!
                    )
                    precondition(result == nil)

                default:
                    preconditionFailure("Unknown operation")
                }
            }
        }

        @Test
        func `Offsets and clamps agree with wider arithmetic at both integer extremes`() {
            let offsets = [Int.min, Int.min + 1, -100, -17, -1, 0, 1, 17, 100, Int.max - 1, Int.max]
            for position in (0..<17) {
                let value = Finite.Ordinal<17>(exactly: position)!
                for offset in offsets {
                    let mathematical = Int128(position) + Int128(offset)
                    let expected = (0..<17).contains(mathematical) ? UInt(mathematical) : nil
                    #expect(value.offset(by: Difference(exactly: offset))?.underlying.rawValue == expected)
                    let clamped = max(0, min(mathematical, 16))
                    #expect(value.clamped(offsetBy: Difference(exactly: offset)).underlying.rawValue == UInt(clamped))
                }
            }
        }

        @Test
        func `An offset past every signed integer leaves the domain at the end it points to`() {
            let value = Finite.Ordinal<17>(exactly: 3)!
            let forward = Ordinal::Ordinal(UInt.max) - Ordinal::Ordinal.zero
            let backward = Ordinal::Ordinal.zero - Ordinal::Ordinal(UInt.max)
            #expect(value.offset(by: forward) == nil)
            #expect(value.offset(by: backward) == nil)
            #expect(value.clamped(offsetBy: forward) == 16)
            #expect(value.clamped(offsetBy: backward) == 0)
        }

        @Test
        func `A product past the largest integer composes no ordinal even where it wraps to the domain`() {
            let row = Finite.Ordinal<4_294_968_305>(exactly: 1)!
            let column = Finite.Ordinal<4_294_968_305>(exactly: 1)!
            let composed: Finite.Ordinal<8_667_245_021_409>? = .composed(row: row, column: column)
            #expect(composed == nil)
            let value = Finite.Ordinal<8_667_245_021_409>(exactly: 1)!
            let coordinates: (Finite.Ordinal<4_294_968_305>, Finite.Ordinal<4_294_968_305>)? = value.decomposed()
            #expect(coordinates == nil)
        }

        @Test
        func `A singleton retains its sole ordinal under every clamped offset`() {
            let value = Finite.Ordinal<1>(exactly: 0)!
            for offset in [Int.min, -1, 0, 1, Int.max] {
                #expect(value.clamped(offsetBy: Difference(exactly: offset)) == value)
                #expect((value.offset(by: Difference(exactly: offset)) != nil) == (offset == 0))
            }
        }

        @Test
        func `Wide bounded positions retain exact offsets and endpoint clamps`() {
            let position = 4_294_967_295
            #expect(Finite.Ordinal<4_294_967_296>(exactly: position)!.offset(by: Difference(exactly: -position))?.underlying.rawValue == 0)
            #expect(
                Finite.Ordinal<4_294_967_296>(exactly: position)!.offset(by: Difference(0))?.underlying.rawValue == UInt(position)
            )
            #expect(Finite.Ordinal<4_294_967_296>(exactly: position)!.offset(by: Difference(1))?.underlying.rawValue == nil)
            #expect(Finite.Ordinal<4_294_967_296>(exactly: position)!.offset(by: Difference(exactly: Int.max))?.underlying.rawValue == nil)
            #expect(Finite.Ordinal<4_294_967_296>(exactly: position)!.offset(by: Difference(exactly: Int.min))?.underlying.rawValue == nil)
            #expect(
                Finite.Ordinal<4_294_967_296>(exactly: position)!.clamped(offsetBy: Difference(exactly: Int.max)).underlying.rawValue
                    == UInt(position)
            )
            #expect(
                Finite.Ordinal<4_294_967_296>(exactly: position)!.clamped(offsetBy: Difference(exactly: Int.min)).underlying.rawValue == 0
            )
        }

        @Test
        func `Row major products agree with independent coordinate arithmetic`() {
            for row in (0..<3) {
                for column in 0..<7 {
                    let expected = row * 7 + column
                    let value: Finite.Ordinal<21>? = .composed(
                        row: Finite.Ordinal<3>(exactly: row)!,
                        column: Finite.Ordinal<7>(exactly: column)!
                    )
                    #expect(value?.underlying.rawValue == UInt(expected))
                    let coordinates: (Finite.Ordinal<3>, Finite.Ordinal<7>)? =
                        Finite.Ordinal<21>(exactly: expected)!.decomposed()
                    #expect(coordinates?.0.underlying.rawValue == UInt(row))
                    #expect(coordinates?.1.underlying.rawValue == UInt(column))
                }
            }
        }

        @Test
        func `Wide representable products preserve the final row and column`() {
            let row = Finite.Ordinal<65536>(exactly: 65_535)!
            let column = Finite.Ordinal<65536>(exactly: 65_535)!
            #expect(
                Finite.Ordinal<4_294_967_296>.composed(row: row, column: column)?.underlying.rawValue
                    == 4_294_967_295
            )
            let coordinates: (Finite.Ordinal<65536>, Finite.Ordinal<65536>)? =
                Finite.Ordinal<4_294_967_296>.composed(row: row, column: column)?.decomposed()
            #expect(coordinates?.0 == row)
            #expect(coordinates?.1 == column)
        }

        @Test
        func `Empty and negative dimensions cannot decompose a nonempty domain`() {
            let value = Finite.Ordinal<4>(exactly: 1)!
            let emptyRows: (Finite.Ordinal<0>, Finite.Ordinal<4>)? = value.decomposed()
            let emptyColumns: (Finite.Ordinal<4>, Finite.Ordinal<0>)? = value.decomposed()
            let negativeIsNil =
                (value.decomposed() as (Finite.Ordinal<-2>, Finite.Ordinal<-2>)?) == nil
            #expect(emptyRows == nil)
            #expect(emptyColumns == nil)
            #expect(negativeIsNil)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Constructing an ordinal for an empty domain is rejected`() async {
            await withKnownIssue("Swift integer generic specialization collision: https://github.com/swiftlang/swift/issues/90739", isIntermittent: true) {
                await #expect(processExitsWith: .failure) {
                    print(Finite.Ordinal<0>.init(_unchecked: Ordinal::Ordinal(UInt(0))).underlying.rawValue)
                }
            } when: {
                !_isDebugAssertConfiguration()
            } matching: { issue in
                guard case .expectationFailed = issue.kind else { return false }
                return issue.description.contains("EXIT_SUCCESS")
            }
        }

        @Test
        func `Distinct finite bounds retain distinct runtime type identities`() {
            withKnownIssue("Swift integer generic metadata collision: https://github.com/swiftlang/swift/issues/90739") {
                #expect(ObjectIdentifier(Finite.Bound<0>.self) != ObjectIdentifier(Finite.Bound<4_294_967_296>.self))
            } matching: { issue in
                if case .expectationFailed = issue.kind { return true }
                return false
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `The compatibility initializer rejects the upper bound of its domain`() async {
            await #expect(processExitsWith: .failure) {
                print(Finite.Ordinal<2>.init(_unchecked: Ordinal::Ordinal(UInt(2))).underlying.rawValue)
            }
        }
    }
}
