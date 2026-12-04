import Finite

func proof() {
    let invalid: Finite.Ordinal<3> = .init(Ordinal(99))
    print(invalid)
}
