#if Algebra
    public import Algebra
    public import Cardinal
    import Index
    public import Ordinal
    import Tagged

    extension Algebra.Group where Element: Finite.Enumerable {

        @inlinable
        public static var cyclic: Self? {
            guard let identity = Element(Ordinal.zero) else { return nil }
            return .init(
                identity: identity,
                combining: { lhs, rhs in
                    let addend = Cardinal(rhs.ordinal)
                    let gap = Element.count.subtract.saturating(Cardinal(lhs.ordinal))
                    let sum = addend >= gap ? Ordinal(addend.subtract.saturating(gap)) : Ordinal(UInt(Cardinal(lhs.ordinal)) &+ UInt(addend))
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
