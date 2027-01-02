public import Finite

extension Finite::Finite {

    public enum Laws {}
}

extension Finite::Finite.Laws {

    public static func holding<Value: Finite::Finite.Capacity>(
        _: Value.Type,
        _ capacity: Cardinal
    ) -> Bool {
        Value.capacity == capacity
    }

    public static func enumerating<Value: Finite::Finite.Enumerable>(_: Value.Type) -> Bool {
        var ordinals: [Ordinal] = []
        var ordinal = Ordinal.zero
        var keeps = true
        while ordinal.rawValue < Value.count.rawValue {
            ordinals.append(ordinal)
            let value = Value(ordinal)
            keeps = keeps && value?.ordinal == ordinal
            ordinal = ordinal.successor.saturating()
        }
        let beyond = Value(ordinal) == nil
        let listed = Value.allCases.map(\.ordinal)
        return keeps && beyond && listed == ordinals
    }
}
