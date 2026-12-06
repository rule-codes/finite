public import Cardinal
public import Ordinal

extension Finite::Finite.Enumeration {

    public struct Iterator: IteratorProtocol, Sendable {
        @usableFromInline
        var index: Ordinal::Ordinal = .zero

        @inlinable
        package init() {}
    }
}

extension Finite::Finite.Enumeration.Iterator {

    @inlinable
    public mutating func next() -> Element? {
        guard index < Element.count else { return nil }
        defer { index = index.successor.saturating() }
        return Element(_unchecked: (), ordinal: index)
    }
}

#if Iterator
    public import Iterator
    extension Finite::Finite.Enumeration.Iterator: Iterator::Iterator.`Protocol` {}
#endif
