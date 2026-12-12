/// Registers a `DebugMenuItem` type for automatic runtime discovery.
@attached(member, names: named(_debug_menu_item), named(_DebugMenuRegistration))
public macro DebugMenuEntry() = #externalMacro(
    module: "DebugMenuKitMacros",
    type: "DebugMenuEntryMacro"
)

// Used only by macro expansions in client modules.
@_documentation(visibility: internal)
public protocol _DebugMenuEntryMetadata {
    static var sortKey: String { get }
    static var fileID: String { get }
    static var itemType: any DebugMenuItem.Type { get }
}
