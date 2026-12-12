import SwiftSyntax
import SwiftSyntaxMacros

public struct DebugMenuEntryMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let typeName = declaration.debugMenuTypeName else { throw DebugMenuEntryMacroError.notANominalType }
        let conforms = declaration.inheritanceClause?.inheritedTypes.contains { inheritedType in
            inheritedType.type.as(IdentifierTypeSyntax.self)?.name.text == "DebugMenuItem"
                || inheritedType.type.as(MemberTypeSyntax.self)?.name.text == "DebugMenuItem"
        } ?? false
        guard conforms else { throw DebugMenuEntryMacroError.missingDebugMenuItemConformance }
        guard let file = context.location(of: node)?.file.as(StringLiteralExprSyntax.self),
              let segment = file.segments.first?.as(StringSegmentSyntax.self),
              let module = segment.content.text.split(separator: "/").first else {
            throw DebugMenuEntryMacroError.missingModule
        }
        let containers = context.lexicalContext.reversed().compactMap { scope -> String? in
            if let ext = scope.as(ExtensionDeclSyntax.self) {
                return ext.extendedType.trimmedDescription
            }
            return scope.asProtocol((any NamedDeclSyntax).self)?.name.text
        }
        let key = ([String(module)] + containers + [typeName]).joined(separator: ".")
        return [
            """
            private enum _DebugMenuRegistration: DebugMenuKit._DebugMenuEntryMetadata {
                nonisolated static let sortKey = \(literal: key)
                nonisolated static let fileID = #fileID
                nonisolated static var itemType: any DebugMenuKit.DebugMenuItem.Type { \(raw: typeName).self }
            }
            """,
            """
            @section("__DATA_CONST,__debug_menu_kit")
            @used
            private nonisolated static let _debug_menu_item: @convention(c) () -> UnsafeRawPointer = {
                unsafeBitCast(_DebugMenuRegistration.self, to: UnsafeRawPointer.self)
            }
            """,
        ]
    }
}

private extension DeclGroupSyntax {
    var debugMenuTypeName: String? {
        if let declaration = self.as(StructDeclSyntax.self) { return declaration.name.text }
        if let declaration = self.as(ClassDeclSyntax.self) { return declaration.name.text }
        return nil
    }
}

enum DebugMenuEntryMacroError: Error, CustomStringConvertible {
    case missingModule
    case notANominalType
    case missingDebugMenuItemConformance

    var description: String {
        switch self {
        case .missingModule: return "@DebugMenuEntry requires a module-qualified source file ID."
        case .notANominalType: return "@DebugMenuEntry can only be applied to a struct or class."
        case .missingDebugMenuItemConformance: return "@DebugMenuEntry requires the type to conform to DebugMenuItem."
        }
    }
}
