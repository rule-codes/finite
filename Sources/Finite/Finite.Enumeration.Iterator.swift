public import Ordinal

extension Finite::Finite.Enumeration {

    public struct Iterator: IteratorProtocol, Sendable, Hashable {
        @usableFromInline
        var index: Ordinal::Ordinal = .zero

        @inlinable
        package init() {}
    }
}

extension Finite::Finite.Enumeration.Iterator {

    @inlinable
    public mutating func next() -> Element? {
        guard let element = Element(index) else { return nil }
        index = index.successor.saturating()
        return element
    }
}

#if Iterator
    public import Iterator
    extension Finite::Finite.Enumeration.Iterator: Iterator::Iterator.`Protocol` {}
#endif
