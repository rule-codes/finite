import Finite

func proof() {
    let value: Finite.Ordinal<3> = 1
    let invalid = value + 99
    print(invalid)
}
