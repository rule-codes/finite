public import Ordinal

extension Swift.InlineArray {

    @inlinable
    public subscript(_ position: Finite::Finite.Ordinal<count>) -> Element {
        get { self[Int(bitPattern: position.underlying)] }
        _modify { yield &self[Int(bitPattern: position.underlying)] }
    }
}
