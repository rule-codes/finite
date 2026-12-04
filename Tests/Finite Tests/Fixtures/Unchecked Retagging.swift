import Finite

func proof() {
    let value: Finite.Ordinal<3> = 1
    let invalid: Finite.Ordinal<1> = value.retag(Finite.Bound<1>.self)
    print(invalid)
}
