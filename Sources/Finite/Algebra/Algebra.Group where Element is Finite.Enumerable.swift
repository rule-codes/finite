#if Algebra
    public import Algebra
    public import Cardinal
    import Index
    public import Ordinal
    import Tagged

    extension Algebra.Group where Element: Finite.Enumerable {

        @inlinable
        public static var cyclic: Self {
            .init(
                identity: Element(_unchecked: (), ordinal: .zero),
                combining: { lhs, rhs in
                    let sum = (lhs.ordinal + Cardinal(rhs.ordinal)) % Element.count
                    return Element(_unchecked: (), ordinal: sum)
                },
                inverting: { value in
                    guard value.ordinal > .zero else { return value }
                    let inverse = Element.count.subtract.saturating(Cardinal(value.ordinal))
                    return Element(_unchecked: (), ordinal: Ordinal(inverse))
                }
            )
        }
    }
#endif
