#if Tagged
    public import Ordinal
    public import Tagged

    extension Tagged::Tagged
    where Underlying: Finite::Finite.Enumerable, Tag: ~Copyable & ~Escapable {

        @inlinable
        public static var first: Self? {
            Underlying(Ordinal::Ordinal.zero).map { Self(_unchecked: $0) }
        }

        @inlinable
        public static var last: Self? {
            Underlying(Ordinal::Ordinal(Underlying.count).predecessor.saturating()).map { Self(_unchecked: $0) }
        }
    }
#endif
