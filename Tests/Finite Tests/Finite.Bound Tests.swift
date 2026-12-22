import Finite
import Testing

extension Finite::Finite {
    @Suite
    struct `Finite.Bound Tests` {

        @Test
        func `all values of one bound are the same value`() {
            #expect(Set([Finite.Bound<3>(), Finite.Bound<3>()]).count == 1)
        }
    }
}
