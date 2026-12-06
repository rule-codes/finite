#if Tagged
    public import Cardinal
    public import Index
    public import Ordinal
    public import Tagged

    extension Finite::Finite.Enumeration: Swift::Collection {

        public typealias Index = Index::Index<Element>

        @inlinable
        public var startIndex: Index { Index(_unchecked: .zero) }

        @inlinable
        public var endIndex: Index {
            Index(_unchecked: Ordinal::Ordinal(Element.count.rawValue))
        }

        @inlinable
        public subscript(position: Index) -> Element {
            precondition(position.underlying.rawValue < Element.count.rawValue, "Index lies outside the enumeration")
            return Element(_unchecked: (), ordinal: position.underlying)
        }

        @inlinable
        public func index(after i: Index) -> Index {
            precondition(i.underlying.rawValue < Element.count.rawValue, "Cannot advance past the enumeration end")
            return Index(_unchecked: Ordinal::Ordinal(i.underlying.rawValue + 1))
        }
    }

#endif

#if !Tagged
    public import Cardinal
    public import Difference
    public import Ordinal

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
            guard let count = Int(exactly: Element.count.rawValue) else {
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
