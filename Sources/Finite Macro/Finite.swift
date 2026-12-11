#if Syntax
    @attached(member, names: named(AllCases), named(count), named(ordinal), named(init))
    @attached(extension, conformances: Finite::Finite.Enumerable, Swift::CaseIterable, names: named(AllCases), named(count), named(ordinal), named(init))
    public macro Finite() = #externalMacro(module: "Finite_Macro_Plugin", type: "Derive")
#endif
