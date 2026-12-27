public import Ordinal

extension Swift.InlineArray {

    @inlinable
    public subscript(_ position: Finite::Finite.Ordinal<count>) -> Element {
        get { self[Int(bitPattern: position.underlying)] }
        set { self[Int(bitPattern: position.underlying)] = newValue }
    }
}
