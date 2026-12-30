public import Cardinal
public import Difference
public import Index
public import Ordinal
public import Tagged

extension Finite::Finite {

    public struct Enumeration<Element: Finite::Finite.Enumerable>: Swift::Sequence, Sendable, Hashable {

        @inlinable
        public init() {}
    }
}

extension Finite::Finite.Enumeration: Swift::Collection {

    public typealias Index = Index::Index<Element>

    @inlinable
    public var startIndex: Index { Index(_unchecked: .zero) }

    @inlinable
    public var endIndex: Index {
        Index(_unchecked: Ordinal::Ordinal(Element.count))
    }

    @inlinable
    public subscript(position: Index) -> Element {
        guard let element = Element(position.underlying) else {
            preconditionFailure("Index lies outside the enumeration")
        }
        return element
    }

    @inlinable
    public func index(after i: Index) -> Index {
        precondition(i.underlying < Element.count, "Cannot advance past the enumeration end")
        return Index(_unchecked: i.underlying.successor.saturating())
    }
}

extension Finite::Finite.Enumeration: Swift::BidirectionalCollection {

    @inlinable
    public func index(before i: Index) -> Index {
        precondition(
            i.underlying > .zero && i.underlying <= Element.count,
            "Cannot retreat from this enumeration index"
        )
        return Index(_unchecked: i.underlying.predecessor.saturating())
    }
}

extension Finite::Finite.Enumeration: Swift::RandomAccessCollection {

    @inlinable
    public var count: Int {
        guard let count = Int(exactly: Element.count) else {
            preconditionFailure("Enumeration count is not representable as Int")
        }
        return count
    }

    @inlinable
    public func distance(from start: Index, to end: Index) -> Int {
        precondition(
            start.underlying <= Element.count && end.underlying <= Element.count,
            "Distance requires valid enumeration indices"
        )
        guard let distance = Int(exactly: end.underlying - start.underlying) else {
            preconditionFailure("Enumeration distance is not representable as Int")
        }
        return distance
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int) -> Index {
        precondition(i.underlying <= Element.count, "Offset requires a valid enumeration index")
        let position: Ordinal::Ordinal
        do {
            position = try i.underlying + Difference(exactly: distance)
        } catch {
            preconditionFailure("Offset lies outside the enumeration")
        }
        precondition(position <= Element.count, "Offset lies outside the enumeration")
        return Index(_unchecked: position)
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int, limitedBy limit: Index) -> Index? {
        precondition(
            i.underlying <= Element.count && limit.underlying <= Element.count,
            "Limited offset requires valid enumeration indices"
        )
        let offset = Difference(exactly: distance)
        let available = limit.underlying - i.underlying
        if distance >= 0 {
            if i.underlying <= limit.underlying && offset > available { return nil }
        } else {
            if limit.underlying <= i.underlying && offset < available { return nil }
        }
        return index(i, offsetBy: distance)
    }
}

extension Finite::Finite.Enumeration {

    @inlinable
    public func makeIterator() -> Iterator {
        Iterator()
    }

    @inlinable
    public func element(at position: Ordinal::Ordinal) -> Element? {
        Element(position)
    }
}
