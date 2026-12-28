# finite

Use this package when a type has finitely many values and you want to number them, enumerate them all, or move between a value and its position.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/finite", branch: "main")`
- `.product(name: "Finite Macro", package: "finite")`
- `.product(name: "Finite", package: "finite")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Finite Macro` (library)
- `Finite` (library)

## Traits

- `Algebra`
- `Polarity`
- `Tagged`
- `Iterator`
- `Syntax`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Finite

- `Finite` (enum)
- `Finite.Bound` (struct)
- `Finite.Capacity` (protocol)
- `Finite.Cardinality` (enum)
- `Finite.Enumerable` (protocol)
- `Finite.Enumeration` (struct)
- `Finite.Enumeration.Index` (typealias)
- `Finite.Enumeration.Iterator` (struct)
- `Finite.Ordinal` (struct)
- `Finite.Ordinal.Count` (typealias)
- `Finite.Ordinal.Domain` (typealias)
- `Finite.Ordinal.Offset` (typealias)
- `Finite.Ordinal.Underlying` (typealias)
- `Tagged.Bounded` (typealias)

### Finite_Macro

- `Finite()` (macro)

### Finite_Macro_Plugin

- `Derivation` (enum)
