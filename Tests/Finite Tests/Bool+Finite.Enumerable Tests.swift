import Finite
import Standard_Library_Extensions_Test_Support
import Testing

@Suite struct `Bool+Finite.Enumerable Tests` {

    @Test func `False is position zero and true position one`() {
        #expect(Bool.count == 2)
        #expect(false.ordinal == 0)
        #expect(true.ordinal == 1)
        #expect(Bool(0) == false)
        #expect(Bool(1) == true)
        #expect(Bool(2) == nil)
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test(.hang) func `The unchecked construction stops at the first position past true`() async {
            await #expect(processExitsWith: .failure) {
                print(Bool(_unchecked: (), ordinal: 2))
            }
        }
    #endif
}
