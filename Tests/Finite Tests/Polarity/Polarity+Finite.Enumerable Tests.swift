#if Polarity
    import Cardinal
    import Finite
    import Ordinal
    import Polarity
    import Standard_Library_Extensions_Test_Support
    import Testing

    extension Finite::Finite {
        @Suite
        struct `Polarity+Finite.Enumerable Tests` {

            @Test
            func `positive is position zero and negative position one`() {
                #expect(Polarity.count == 2)
                #expect(Polarity.positive.ordinal == 0)
                #expect(Polarity.negative.ordinal == 1)
                #expect(Polarity(0) == .positive)
                #expect(Polarity(1) == .negative)
                #expect(Polarity(2) == nil)
            }

            #if os(macOS) || os(Linux) || os(Windows)
                @Test(.hang)
                func `the unchecked construction stops at the first position past negative`() async {
                    await #expect(processExitsWith: .failure) {
                        print(Polarity(_unchecked: (), ordinal: 2))
                    }
                }
            #endif
        }
    }
#endif
