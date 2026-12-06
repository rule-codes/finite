public import Cardinal
public import Difference
public import Ordinal

#if Tagged
    public import Index
    public import Tagged
#endif

extension Finite::Finite {

    public struct Enumeration<Element: Finite::Finite.Enumerable>: Swift::Sequence, Sendable {

        @inlinable
        public init() {}
    }
}

#if Tagged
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
            precondition(position.underlying < Element.count, "Index lies outside the enumeration")
            return Element(_unchecked: (), ordinal: position.underlying)
        }

        @inlinable
        public func index(after i: Index) -> Index {
            precondition(i.underlying < Element.count, "Cannot advance past the enumeration end")
            return Index(_unchecked: i.underlying.successor.saturating())
        }
    }
#endif

#if !Tagged
    extension Finite::Finite.Enumeration: Swift::RandomAccessCollection {

        public typealias Index = Ordinal::Ordinal

        @inlinable
        public var startIndex: Index { .zero }

        @inlinable
        public var endIndex: Index { Ordinal::Ordinal(Element.count) }

        @inlinable
        public subscript(position: Index) -> Element {
            guard let value = element(at: position) else {
                preconditionFailure("Index lies outside the enumeration")
            }
            return value
        }

        @inlinable
        public func index(after i: Index) -> Index {
            precondition(i < endIndex, "Cannot advance past the enumeration end")
            return i.successor.saturating()
        }

        @inlinable
        public func index(before i: Index) -> Index {
            precondition(i > startIndex && i <= endIndex, "Cannot retreat before the enumeration start")
            return i.predecessor.saturating()
        }

        @inlinable
        public var count: Int {
            guard let count = Int(exactly: Element.count) else {
                preconditionFailure("Enumeration count is not representable as Int")
            }
            return count
        }

        @inlinable
        public func distance(from start: Index, to end: Index) -> Int {
            precondition(start <= endIndex && end <= endIndex, "Distance requires valid enumeration indices")
            guard let distance = Int(exactly: end - start) else {
                preconditionFailure("Enumeration distance is not representable as Int")
            }
            return distance
        }

        @inlinable
        public func index(_ i: Index, offsetBy distance: Int) -> Index {
            precondition(i <= endIndex, "Offset requires a valid enumeration index")
            let position: Index
            do {
                position = try i + Difference(exactly: distance)
            } catch {
                preconditionFailure("Offset lies outside the enumeration")
            }
            precondition(position <= endIndex, "Offset lies outside the enumeration")
            return position
        }

        @inlinable
        public func index(_ i: Index, offsetBy distance: Int, limitedBy limit: Index) -> Index? {
            precondition(i <= endIndex && limit <= endIndex, "Limited offset requires valid enumeration indices")
            let offset = Difference(exactly: distance)
            let available = limit - i
            if distance >= 0 {
                if i <= limit && offset > available { return nil }
            } else {
                if limit <= i && offset < available { return nil }
            }
            return index(i, offsetBy: distance)
        }
    }
#endif

#if Tagged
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
#endif

#if Tagged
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
#endif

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

#if Iterator
    public import Iterator
    extension Finite::Finite.Enumeration.Iterator: Iterator::Iterator.`Protocol` {}
#endif
