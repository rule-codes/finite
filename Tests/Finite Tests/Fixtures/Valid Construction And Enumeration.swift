import Finite

func proof() {
    let arbitrary: Tagged<CapacityThree, Ordinal> = .init(Ordinal(99))
    guard let checked = Finite.Ordinal<3>(Ordinal(2)) else {
        preconditionFailure("Ordinal 2 is within 0..<3")
    }
    let values = Array(Finite.Ordinal<3>.allCases)
    requireEnumerable(Finite.Ordinal<3>.self)
    requireCaseIterable(Finite.Ordinal<3>.self)
    let index: Index<Int>.Bounded<3> = checked.bounded()
    let retagged: Index<String>.Bounded<3> = index.retag(String.self)
    let unbounded: Index<String> = retagged.bounded()
    let reconstructed: Index<String>.Bounded<3>? = unbounded.bounded()
    precondition(arbitrary.underlying.rawValue == 99)
    precondition(values.map { $0.underlying.rawValue } == [0, 1, 2])
    precondition(reconstructed?.underlying == checked)
}
