import Carrier
import Finite

func requireCarrier<T: Carrier.`Protocol`>(_ type: T.Type) {}

func proof() {
    requireCarrier(Finite.Ordinal<3>.self)
}
