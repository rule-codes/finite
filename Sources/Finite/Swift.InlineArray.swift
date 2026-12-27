public import Ordinal

extension Swift.InlineArray where Element: ~Copyable {

    @inlinable
    public subscript(_ position: Finite::Finite.Ordinal<count>) -> Element {
        _read { yield self[Int(bitPattern: position.underlying)] }
        _modify { yield &self[Int(bitPattern: position.underlying)] }
    }
}
