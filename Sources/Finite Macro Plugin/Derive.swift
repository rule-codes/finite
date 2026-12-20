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
            return ["Enumerable", "CaseIterable"].allSatisfy { name in
                inherited.contains { $0 == name || $0.hasSuffix("." + name) }
            }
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
            return try Derivation.extensions(of: declaration, type: TypeSyntax(stringLiteral: "Self"))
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
            let inherited = Set(
                declaration.inheritanceClause?.inheritedTypes.compactMap {
                    $0.type.trimmedDescription.split(separator: ".").last.map(String.init)
                } ?? []
            )
            return try Derivation.extensions(of: declaration, type: type).map { generated in
                var result = generated
                if var clause = result.inheritanceClause {
                    let remaining = Array(
                        clause.inheritedTypes.filter { item in
                            guard let leaf = item.type.trimmedDescription.split(separator: ".").last else { return true }
                            return !inherited.contains(String(leaf))
                        }
                    )
                    clause.inheritedTypes = InheritedTypeListSyntax(
                        remaining.enumerated().map { index, item in
                            var item = item
                            item.trailingComma = index == remaining.indices.last ? nil : .commaToken(trailingTrivia: .space)
                            return item
                        }
                    )
                    result.inheritanceClause = clause.inheritedTypes.isEmpty ? nil : clause
                }
                return result
            }
        }
    }
#endif
