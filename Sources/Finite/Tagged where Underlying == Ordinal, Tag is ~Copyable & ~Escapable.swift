#if Tagged
    public import Ordinal
    public import Tagged

    extension Tagged::Tagged
    where Underlying == Ordinal::Ordinal, Tag: ~Copyable & ~Escapable {

        public typealias Bounded<let N: Int> =
            Tagged::Tagged<Tag, Finite::Finite.Ordinal<N>>
    }

    extension Tagged::Tagged
    where Underlying == Ordinal::Ordinal, Tag: ~Copyable & ~Escapable {

        @inlinable
        public init<let N: Int>(
            _ bounded: Tagged::Tagged<Tag, Finite::Finite.Ordinal<N>>
        ) {
            self = bounded.map { $0.underlying }
        }

        /// The same position bounded by `N`, or nil when it lies outside zero up to `N`.
        @inlinable
        public func bounded<let N: Int>() -> Tagged::Tagged<Tag, Finite::Finite.Ordinal<N>>? {
            guard let finite = Finite::Finite.Ordinal<N>(underlying) else { return nil }
            return Tagged::Tagged<Tag, Finite::Finite.Ordinal<N>>(_unchecked: finite)
        }
    }

#endif
