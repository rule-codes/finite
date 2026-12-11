extension Finite {

    public enum Cardinality {}
}

extension Finite.Cardinality {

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

    public static func sum(exactly summands: [UInt]) -> UInt? {
        var accumulated: UInt = 0
        for next in summands {
            let result = accumulated.addingReportingOverflow(next)
            guard !result.overflow else { return nil }
            accumulated = result.partialValue
        }
        return accumulated
    }

    public static func product(_ factors: [UInt]) -> UInt {
        guard let value = product(exactly: factors) else { preconditionFailure("Finite product cardinality exceeds UInt") }
        return value
    }

    public static func sum(_ summands: [UInt]) -> UInt {
        guard let value = sum(exactly: summands) else { preconditionFailure("Finite sum cardinality exceeds UInt") }
        return value
    }
}
