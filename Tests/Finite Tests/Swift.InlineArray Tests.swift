import Finite
import Testing

@Suite struct `Swift.InlineArray Tests` {

    @Test func `Every bounded position reads its own element`() {
        let letters: InlineArray<3, Character> = ["a", "b", "c"]
        #expect(Finite.Ordinal<3>.allCases.map { letters[$0] } == ["a", "b", "c"])
    }

    @Test func `A write at a bounded position changes that element alone`() {
        var numbers: InlineArray<3, Int> = [1, 2, 3]
        let last: Finite.Ordinal<3> = 2
        numbers[last] = 9
        #expect(Finite.Ordinal<3>.allCases.map { numbers[$0] } == [1, 2, 9])
    }

    @Test func `A write through two positions changes that entry of a nested array alone`() {
        var rows: InlineArray<2, InlineArray<3, Int>> = [[1, 2, 3], [4, 5, 6]]
        let row: Finite.Ordinal<2> = 1
        let column: Finite.Ordinal<3> = 2
        rows[row][column] = 9
        let entries = Finite.Ordinal<2>.allCases.map { row in
            Finite.Ordinal<3>.allCases.map { rows[row][$0] }
        }
        #expect(entries == [[1, 2, 3], [4, 5, 9]])
    }

    @Test func `A position past the end does not exist`() {
        #expect(Finite.Ordinal<3>(exactly: 3) == nil)
        #expect(Finite.Ordinal<3>(exactly: 2) != nil)
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test func `A literal past the end stops where the position is made`() async {
            await #expect(processExitsWith: .failure) {
                let position: Finite.Ordinal<3> = 3
                _ = position
            }
        }
    #endif

    @Test
    func `an element that cannot be copied is read and changed in place`() {
        struct Seat: ~Copyable {
            var taken: Int
        }

        var seats: InlineArray<2, Seat> = InlineArray { index in Seat(taken: index) }
        seats[1 as Finite.Ordinal<2>].taken += 5
        #expect(seats[0 as Finite.Ordinal<2>].taken == 0)
        #expect(seats[1 as Finite.Ordinal<2>].taken == 6)
    }
}
