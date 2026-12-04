extension Finite {

    /// The checked arithmetic that counts the values of finite sums and products.
    public enum Cardinality {}
}

extension Finite.Cardinality {

    /// The count of a product, or nil when it does not fit in a `UInt`.
    ///
    /// A zero factor makes a product empty even when another partial product would overflow.
    public static func product(exactly factors: [UInt]) -> UInt? {
        if factors.contains(0) { return 0 }
        var accumulated: UInt = 1
        for next in factors {
            let result = accumulated.multipliedReportingOverflow(by: next)
            guard !result.overflow else { return nil }
            accumulated = result.partialValue
        }
        return accumulated
    }

    /// The count of a sum, or nil when it does not fit in a `UInt`.
    public static func sum(exactly summands: [UInt]) -> UInt? {
        var accumulated: UInt = 0
        for next in summands {
            let result = accumulated.addingReportingOverflow(next)
            guard !result.overflow else { return nil }
            accumulated = result.partialValue
        }
        return accumulated
    }

    /// The count of a product; traps when it does not fit in a `UInt`.
    public static func product(_ factors: [UInt]) -> UInt {
        guard let value = product(exactly: factors) else { preconditionFailure("Finite product cardinality exceeds UInt") }
        return value
    }

    /// The count of a sum; traps when it does not fit in a `UInt`.
    public static func sum(_ summands: [UInt]) -> UInt {
        guard let value = sum(exactly: summands) else { preconditionFailure("Finite sum cardinality exceeds UInt") }
        return value
    }
}

extension Finite {

    @available(*, deprecated, renamed: "Cardinality.product(exactly:)")
    public static func productCardinalityIfRepresentable(_ factors: [UInt]) -> UInt? {
        Cardinality.product(exactly: factors)
    }

    @available(*, deprecated, renamed: "Cardinality.sum(exactly:)")
    public static func sumCardinalityIfRepresentable(_ summands: [UInt]) -> UInt? {
        Cardinality.sum(exactly: summands)
    }

    @available(*, deprecated, renamed: "Cardinality.product(_:)")
    public static func productCardinality(_ factors: [UInt]) -> UInt {
        Cardinality.product(factors)
    }

    @available(*, deprecated, renamed: "Cardinality.sum(_:)")
    public static func sumCardinality(_ summands: [UInt]) -> UInt {
        Cardinality.sum(summands)
    }
}
