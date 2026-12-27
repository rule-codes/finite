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
}
