#if Tagged
    public import Cardinal
    public import Ordinal
    public import Tagged

    extension Tagged::Tagged
    where Underlying: Finite::Finite.Enumerable, Tag: ~Copyable & ~Escapable {

        @inlinable
        public static var first: Self {
            precondition(Underlying.count.rawValue > 0, "The finite domain is empty")
            return Self(_unchecked: Underlying(_unchecked: (), ordinal: Ordinal::Ordinal.zero))
        }

        @inlinable
        public static var last: Self {
            precondition(Underlying.count.rawValue > 0, "The finite domain is empty")
            return Self(
                _unchecked: Underlying(
                    _unchecked: (),
                    ordinal: Ordinal::Ordinal(Underlying.count.rawValue - 1)
                )
            )
        }
    }
#endif
