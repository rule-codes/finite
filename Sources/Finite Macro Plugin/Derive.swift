#if Syntax
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import SwiftSyntaxMacros
    import Algebra_Shape_Syntax

    struct Derive: MemberMacro, ExtensionMacro {}

    extension Derive {
        private static func isGeneric(_ declaration: some DeclGroupSyntax) -> Bool {
            declaration.as(StructDeclSyntax.self)?.genericParameterClause != nil
                || declaration.as(EnumDeclSyntax.self)?.genericParameterClause != nil
        }

        private static func hasNativeEnumeration(_ declaration: some DeclGroupSyntax) -> Bool {
            let inherited = declaration.inheritanceClause?.inheritedTypes.map { $0.type.trimmedDescription } ?? []
            let spellings: [Set<String>] = [
                ["Enumerable", "Finite.Enumerable", "Finite::Finite.Enumerable"],
                ["CaseIterable", "Swift.CaseIterable", "Swift::CaseIterable"],
            ]
            return spellings.allSatisfy { !$0.isDisjoint(with: inherited) }
        }

        private static func inlineMembers(_ declaration: some DeclGroupSyntax) -> Bool {
            guard !isGeneric(declaration), hasNativeEnumeration(declaration) else { return false }
            return declaration.is(EnumDeclSyntax.self)
                || declaration.memberBlock.members.contains { $0.decl.is(InitializerDeclSyntax.self) }
        }

        static func expansion(
            of node: AttributeSyntax,
            providingMembersOf declaration: some DeclGroupSyntax,
            conformingTo protocols: [TypeSyntax],
            in context: some MacroExpansionContext
        ) throws(Algebra.Shape.Failure) -> [DeclSyntax] {
            guard inlineMembers(declaration) else { return [] }
            return try Derivation.extensions(of: declaration, type: TypeSyntax(stringLiteral: "Self"), enclosing: context.lexicalContext)
                .flatMap { $0.memberBlock.members.map(\.decl) }
        }

        static func expansion(
            of node: AttributeSyntax,
            attachedTo declaration: some DeclGroupSyntax,
            providingExtensionsOf type: some TypeSyntaxProtocol,
            conformingTo protocols: [TypeSyntax],
            in context: some MacroExpansionContext
        ) throws(Algebra.Shape.Failure) -> [ExtensionDeclSyntax] {
            guard !inlineMembers(declaration) else { return [] }
            let conformances = protocols.compactMap { $0.trimmedDescription.split(separator: ".").last.map(String.init) }
            return try Derivation.extensions(of: declaration, type: type, enclosing: context.lexicalContext).map { generated in
                var result = generated
                if let clause = result.inheritanceClause {
                    let wanted = Array(
                        clause.inheritedTypes.filter { item in
                            guard let leaf = item.type.trimmedDescription.split(separator: ".").last else { return false }
                            return conformances.contains(String(leaf))
                        }
                    )
                    var narrowed = clause
                    narrowed.inheritedTypes = InheritedTypeListSyntax(
                        wanted.enumerated().map { index, item in
                            var item = item
                            item.trailingComma = index == wanted.indices.last ? nil : .commaToken(trailingTrivia: .space)
                            return item
                        }
                    )
                    result.inheritanceClause = wanted.isEmpty ? nil : narrowed
                }
                return result
            }
        }
    }
#endif
