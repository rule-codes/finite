import Finite

func proof() {
    let value: Finite.Ordinal<3> = 1
    let invalid: Finite.Ordinal<3> = value.map { _ in Ordinal(99) }
    print(invalid)
}
