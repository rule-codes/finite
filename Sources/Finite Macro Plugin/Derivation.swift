#if Syntax
    public import SwiftSyntax
    import SwiftSyntaxBuilder
    public import Algebra_Shape_Syntax

    public enum Derivation {
    }

    extension Derivation {
        fileprivate struct Alternative {
            let name: String?
            let labels: [String?]
            let types: [String]
        }
    }

    extension Derivation.Alternative {
        var cardinality: String { types.isEmpty ? "Swift.UInt(1)" : "Finite::Finite.Cardinality.product([" + types.map { "\($0).count.rawValue" }.joined(separator: ", ") + "])" }
    }

    extension Derivation {
        private static func hasConditionalInitializer(_ members: MemberBlockItemListSyntax) -> Bool {
            members.contains { member in
                guard let condition = member.decl.as(IfConfigDeclSyntax.self) else { return false }
                return condition.clauses.contains { clause in
                    guard case .decls(let nested) = clause.elements else { return false }
                    return nested.contains { $0.decl.is(InitializerDeclSyntax.self) } || hasConditionalInitializer(nested)
                }
            }
        }

        private static func hasAttributedStoredProperty(_ members: MemberBlockItemListSyntax) -> Bool {
            members.contains { member in
                if let condition = member.decl.as(IfConfigDeclSyntax.self) {
                    return condition.clauses.contains { clause in
                        guard case .decls(let nested) = clause.elements else { return false }
                        return hasAttributedStoredProperty(nested)
                    }
                }
                guard let variable = member.decl.as(VariableDeclSyntax.self), !variable.attributes.isEmpty,
                    !variable.modifiers.contains(where: { $0.name.tokenKind == .keyword(.static) })
                else { return false }
                return variable.bindings.contains { binding in
                    guard let block = binding.accessorBlock else { return true }
                    guard case .accessors(let accessors) = block.accessors else { return false }
                    return accessors.allSatisfy { ["willSet", "didSet"].contains($0.accessorSpecifier.text) }
                }
            }
        }

        private static func access(of declaration: some DeclGroupSyntax, in enclosing: [Syntax]) -> String {
            let declared = Algebra.Shape.Syntax.Recursion.access(of: declaration)
            let restricted = declaration.modifiers.contains { ["internal", "fileprivate", "private"].contains($0.name.text) }
            guard declared.isEmpty, !restricted, let outer = enclosing.first?.as(ExtensionDeclSyntax.self) else { return declared }
            for modifier in outer.modifiers {
                switch modifier.name.text {
                case "public", "package": return modifier.name.text + " "
                case "fileprivate", "private": return "fileprivate "
                default: continue
                }
            }
            return declared
        }

        private static func constructionLabels(
            _ structure: StructDeclSyntax,
            properties: Algebra.Shape.Syntax.Properties
        ) throws(Algebra.Shape.Failure) -> [String?] {
            guard !properties.fields.contains(where: { !$0.isMutable && $0.initial != nil }) else {
                throw Algebra.Shape.Failure("@Finite cannot enumerate initialized constant fields")
            }
            guard !hasConditionalInitializer(structure.memberBlock.members) else {
                throw Algebra.Shape.Failure("@Finite cannot check an initializer inside `#if`")
            }
            guard !hasAttributedStoredProperty(structure.memberBlock.members) else {
                throw Algebra.Shape.Failure("@Finite cannot enumerate a stored property with an attribute or property wrapper")
            }
            guard properties.hasCustomInitializer else { return properties.fields.map { $0.name } }
            for member in structure.memberBlock.members {
                guard let initializer = member.decl.as(InitializerDeclSyntax.self),
                    initializer.optionalMark == nil, initializer.genericParameterClause == nil,
                    initializer.genericWhereClause == nil, initializer.signature.effectSpecifiers == nil,
                    initializer.attributes.isEmpty,
                    let body = initializer.body
                else { continue }
                let parameters = Array(initializer.signature.parameterClause.parameters)
                guard parameters.count == properties.fields.count,
                    body.statements.count == properties.fields.count
                else { continue }
                let matches = zip(zip(properties.fields, parameters), body.statements).allSatisfy { pair, statement in
                    let (field, parameter) = pair
                    let local = parameter.secondName ?? parameter.firstName
                    return parameter.type.trimmedDescription == field.type.trimmedDescription
                        && parameter.attributes.isEmpty && parameter.modifiers.isEmpty
                        && parameter.ellipsis == nil
                        && statement.tokens(viewMode: .sourceAccurate).map(\.text)
                            == ["self", ".", field.name, "=", local.text]
                }
                if matches {
                    return parameters.map { $0.firstName.text == "_" ? nil : $0.firstName.text }
                }
            }
            throw Algebra.Shape.Failure("@Finite requires synthesized or direct fieldwise construction; validating or normalizing initializers need an explicit finite witness")
        }
        public static func extensions(
            of declaration: some DeclGroupSyntax,
            type: some TypeSyntaxProtocol,
            enclosing: [Syntax] = []
        ) throws(Algebra.Shape.Failure) -> [ExtensionDeclSyntax] {
            let alternatives: [Alternative]
            let generics: [String]
            if let structure = declaration.as(StructDeclSyntax.self) {
                let properties = Algebra.Shape.Syntax.Properties(structure)
                guard properties.diagnostics.isEmpty else { throw Algebra.Shape.Failure(properties.diagnostics.joined(separator: "; ")) }
                let labels = try constructionLabels(structure, properties: properties)
                alternatives = [.init(name: nil, labels: labels, types: properties.fields.map { $0.type.trimmedDescription })]
                generics = structure.genericParameterClause?.parameters.map(\.name.text) ?? []
            } else if let enumeration = declaration.as(EnumDeclSyntax.self) {
                guard enumeration.inheritanceClause?.inheritedTypes.allSatisfy({ !["String", "Int", "UInt", "~Copyable", "~Escapable"].contains($0.type.trimmedDescription) }) ?? true else {
                    throw Algebra.Shape.Failure("@Finite requires a Copyable, Escapable sum without raw values")
                }
                guard !enumeration.modifiers.contains(where: { $0.name.tokenKind == .keyword(.indirect) }),
                    !enumeration.memberBlock.members.contains(where: { member in
                        member.decl.as(EnumCaseDeclSyntax.self)?.modifiers.contains { $0.name.tokenKind == .keyword(.indirect) } ?? false
                    })
                else {
                    throw Algebra.Shape.Failure("@Finite does not derive cardinality for recursive types")
                }
                alternatives = Algebra.Shape.Syntax.Recursion.elements(of: enumeration).map { item in
                    .init(
                        name: item.name.text,
                        labels: Algebra.Shape.Syntax.Recursion.parameters(of: item).map { Algebra.Shape.Syntax.Recursion.label(of: $0) },
                        types: Algebra.Shape.Syntax.Recursion.parameters(of: item).map { $0.type.trimmedDescription }
                    )
                }
                generics = enumeration.genericParameterClause?.parameters.map(\.name.text) ?? []
            } else {
                throw Algebra.Shape.Failure("@Finite applies to structs and enums")
            }
            let components = alternatives.flatMap(\.types).filter { spelling in
                spelling.split(whereSeparator: { !$0.isLetter && !$0.isNumber && $0 != "_" })
                    .contains { generics.contains(String($0)) }
            }
            let requirements = Array(Set(components)).sorted().map { "\($0): Finite::Finite.Enumerable" }
            let whereClause = requirements.isEmpty ? "" : " where " + requirements.joined(separator: ", ")
            let access = access(of: declaration, in: enclosing)
            let cardinalities = alternatives.map(\.cardinality)
            let isEnumeration = declaration.is(EnumDeclSyntax.self)
            let isNullarySum = isEnumeration && alternatives.allSatisfy { $0.types.isEmpty }
            let count =
                isNullarySum
                ? "Swift.UInt(\(alternatives.count))"
                : cardinalities.count == 1
                    ? cardinalities[0]
                    : "Finite::Finite.Cardinality.sum([\(cardinalities.joined(separator: ", "))])"
            var ranks: [String] = []
            var unrank: [String] = []
            for (index, alternative) in alternatives.enumerated() {
                let prefix =
                    isNullarySum || index == 0
                    ? "Swift.UInt(\(index))"
                    : "Finite::Finite.Cardinality.sum([\(cardinalities.prefix(index).joined(separator: ", "))])"
                let variables = alternative.types.indices.map { "value\($0)" }
                let values: [String]
                if alternative.name == nil {
                    guard let structure = declaration.as(StructDeclSyntax.self) else {
                        throw Algebra.Shape.Failure("@Finite applies to structs and enums")
                    }
                    values = Algebra.Shape.Syntax.Properties(structure).fields.map { "self.\($0.name)" }
                } else {
                    values = variables
                }
                let steps = values.enumerated().map { pair in
                    "rank = rank * \(alternative.types[pair.offset]).count.rawValue + \(pair.element).ordinal.rawValue"
                }.joined(separator: "\n")
                let result =
                    values.isEmpty
                    ? "return Ordinal::Ordinal(\(prefix))"
                    : "var rank: Swift.UInt = 0\n\(steps)\nreturn Ordinal::Ordinal(\(prefix) + rank)"
                if let name = alternative.name {
                    let pattern = variables.isEmpty ? ".\(name)" : "let .\(name)(\(variables.joined(separator: ", ")))"
                    ranks.append("case \(pattern): \(result)")
                } else {
                    ranks.append(result)
                }
                var build = ""
                for j in alternative.types.indices.reversed() {
                    let fieldType = alternative.types[j]
                    build += "let value\(j): \(fieldType) = \(fieldType)(_unchecked: (), ordinal: Ordinal::Ordinal(remainder % \(fieldType).count.rawValue))\n"
                    build += "remainder /= \(fieldType).count.rawValue\n"
                }
                let arguments = variables.enumerated().map { j, value in (alternative.labels[j].map { "\($0): " } ?? "") + value }.joined(separator: ", ")
                let constructor = alternative.name.map { ".\($0)" + (variables.isEmpty ? "" : "(\(arguments))") } ?? "Self(\(arguments))"
                if !isEnumeration {
                    unrank.append(
                        """
                        \(alternative.types.isEmpty ? "" : "var remainder: Swift.UInt = ordinal.rawValue")
                        \(build)
                        self = \(constructor)
                        """
                    )
                    continue
                }
                unrank.append(
                    """
                    if remaining < \(alternative.cardinality) {
                        \(alternative.types.isEmpty ? "" : "var remainder: Swift.UInt = remaining")
                        \(build)
                        self = \(constructor)
                        return
                    }
                    remaining -= \(alternative.cardinality)
                    """
                )
            }
            let rankBody = isEnumeration ? "switch self {\n\(ranks.joined(separator: "\n"))\n}" : ranks.joined(separator: "\n")
            let unrankBody: String
            if isNullarySum {
                let cases = alternatives.enumerated().map { index, alternative -> String in
                    guard let name = alternative.name else {
                        preconditionFailure("A nullary sum has only named alternatives")
                    }
                    return "case \(index): self = .\(name)"
                }.joined(separator: "\n")
                unrankBody = "switch ordinal.rawValue {\n\(cases)\ndefault: preconditionFailure(\"No finite constructor for ordinal\")\n}"
            } else if isEnumeration {
                unrankBody =
                    "var remaining: Swift.UInt = ordinal.rawValue\n" + unrank.joined(separator: "\n")
                    + "\npreconditionFailure(\"No finite constructor for ordinal\")"
            } else {
                unrankBody = unrank.joined(separator: "\n")
            }
            do {
                return [
                    try ExtensionDeclSyntax(
                        """
                        extension \(type): Finite::Finite.Enumerable, Swift.CaseIterable\(raw: whereClause) {
                            \(raw: access)typealias AllCases = Finite::Finite.Enumeration<Self>
                            \(raw: access)static var count: Cardinal::Cardinal { Cardinal::Cardinal(\(raw: count)) }
                            \(raw: access)var ordinal: Ordinal::Ordinal { \(raw: rankBody) }
                            \(raw: access)init(_unchecked: Void, ordinal: Ordinal::Ordinal) {
                                precondition(ordinal.rawValue < Self.count.rawValue, "Finite ordinal is out of range")
                                \(raw: unrankBody)
                            }
                        }
                        """
                    )
                ]
            } catch {
                throw Algebra.Shape.Failure("@Finite could not build its extension: \(error)")
            }
        }
    }
#endif
