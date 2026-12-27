#if Syntax
    public import SwiftSyntax
    import SwiftSyntaxBuilder
    public import Algebra_Shape_Syntax

    public enum Derivation {
    }

    extension Derivation {
        fileprivate struct Field {
            let label: String?
            let type: String
            let source: String
        }

        fileprivate struct Alternative {
            let name: String?
            let fields: [Field]
        }
    }

    extension Derivation.Alternative {
        var cardinality: String { fields.isEmpty ? "Swift.UInt(1)" : "Finite::Finite.Cardinality.product([" + fields.map { "\($0.type).count.rawValue" }.joined(separator: ", ") + "])" }

        var constructor: String { name.map { ".\($0)" } ?? "Self" }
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
                let fields = zip(labels, properties.fields).map { label, field in
                    Field(label: label, type: field.type.trimmedDescription, source: "self.\(field.name)")
                }
                alternatives = [.init(name: nil, fields: fields)]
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
                        fields: Algebra.Shape.Syntax.Recursion.parameters(of: item).enumerated().map { index, parameter in
                            Field(
                                label: Algebra.Shape.Syntax.Recursion.label(of: parameter),
                                type: parameter.type.trimmedDescription,
                                source: "value\(index)"
                            )
                        }
                    )
                }
                generics = enumeration.genericParameterClause?.parameters.map(\.name.text) ?? []
            } else {
                throw Algebra.Shape.Failure("@Finite applies to structs and enums")
            }
            let components = alternatives.flatMap(\.fields).map(\.type).filter { spelling in
                spelling.split(whereSeparator: { !$0.isLetter && !$0.isNumber && $0 != "_" })
                    .contains { generics.contains(String($0)) }
            }
            let requirements = Array(Set(components)).sorted().map { "\($0): Finite::Finite.Enumerable" }
            let whereClause = requirements.isEmpty ? "" : " where " + requirements.joined(separator: ", ")
            let access = access(of: declaration, in: enclosing)
            let cardinalities = alternatives.map(\.cardinality)
            let isEnumeration = declaration.is(EnumDeclSyntax.self)
            let isNullarySum = isEnumeration && alternatives.allSatisfy { $0.fields.isEmpty }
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
                let steps = alternative.fields.map { field in
                    "rank = rank * \(field.type).count.rawValue + \(field.source).ordinal.rawValue"
                }.joined(separator: "\n")
                let result =
                    alternative.fields.isEmpty
                    ? "return Ordinal::Ordinal(\(prefix))"
                    : "var rank: Swift.UInt = 0\n\(steps)\nreturn Ordinal::Ordinal(\(prefix) + rank)"
                if let name = alternative.name {
                    let pattern = alternative.fields.isEmpty ? ".\(name)" : "let .\(name)(\(alternative.fields.map(\.source).joined(separator: ", ")))"
                    ranks.append("case \(pattern): \(result)")
                } else {
                    ranks.append(result)
                }
                var build = ""
                for (index, field) in alternative.fields.enumerated().reversed() {
                    build += "let value\(index): \(field.type) = \(field.type)(_unchecked: (), ordinal: Ordinal::Ordinal(remainder % \(field.type).count.rawValue))\n"
                    build += "remainder /= \(field.type).count.rawValue\n"
                }
                let arguments = alternative.fields.enumerated().map { index, field in (field.label.map { "\($0): " } ?? "") + "value\(index)" }.joined(separator: ", ")
                let constructor = alternative.constructor + (isEnumeration && alternative.fields.isEmpty ? "" : "(\(arguments))")
                if !isEnumeration {
                    unrank.append(
                        """
                        \(alternative.fields.isEmpty ? "" : "var remainder: Swift.UInt = ordinal.rawValue")
                        \(build)
                        self = \(constructor)
                        """
                    )
                    continue
                }
                unrank.append(
                    """
                    if remaining < \(alternative.cardinality) {
                        \(alternative.fields.isEmpty ? "" : "var remainder: Swift.UInt = remaining")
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
                let cases = alternatives.enumerated().map { "case \($0): self = \($1.constructor)" }.joined(separator: "\n")
                unrankBody = "switch ordinal.rawValue {\n\(cases)\ndefault: preconditionFailure(\"No finite constructor for ordinal\")\n}"
            } else if isEnumeration {
                unrankBody =
                    "var remaining: Swift.UInt = ordinal.rawValue\n" + unrank.joined(separator: "\n")
                    + "\npreconditionFailure(\"No finite constructor for ordinal\")"
            } else {
                unrankBody = unrank.joined(separator: "\n")
            }
            let source = """
                extension \(type.trimmedDescription): Finite::Finite.Enumerable, Swift.CaseIterable\(whereClause) {
                    \(access)typealias AllCases = Finite::Finite.Enumeration<Self>
                    \(access)static var count: Cardinal::Cardinal { Cardinal::Cardinal(\(count)) }
                    \(access)var ordinal: Ordinal::Ordinal { \(rankBody) }
                    \(access)init(_unchecked: Void, ordinal: Ordinal::Ordinal) {
                        precondition(ordinal.rawValue < Self.count.rawValue, "Finite ordinal is out of range")
                        \(unrankBody)
                    }
                }
                """
            do {
                return [try ExtensionDeclSyntax("\(raw: source)")]
            } catch {
                throw Algebra.Shape.Failure("@Finite could not build its extension: \(error)")
            }
        }
    }
#endif
