import Finite

func requireOrdinal<T: Ordinal.`Protocol`>(_ type: T.Type) {}

func proof() {
    requireOrdinal(Finite.Ordinal<3>.self)
}
