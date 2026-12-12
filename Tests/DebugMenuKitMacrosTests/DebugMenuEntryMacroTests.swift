import DebugMenuKitMacros
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest

final class DebugMenuEntryMacroTests: XCTestCase {
    private let testMacros: [String: Macro.Type] = [
        "DebugMenuEntry": DebugMenuEntryMacro.self,
    ]

    func testDebugMenuEntryEmitsDiscoverySectionEntry() {
        for module in ["AccountKit", "NetworkKit"] {
            checkExpansion(module: module)
        }
    }

    private func checkExpansion(module: String) {
        assertMacroExpansion(
            """
            @DebugMenuEntry
            struct DemoMenu: DebugMenuItem {
            }
            """,
            expandedSource: """
            struct DemoMenu: DebugMenuItem {

                private enum _DebugMenuRegistration: DebugMenuKit._DebugMenuEntryMetadata {
                    nonisolated static let sortKey = "\(module).DemoMenu"
                    nonisolated static let fileID = #fileID
                    nonisolated static var itemType: any DebugMenuKit.DebugMenuItem.Type {
                        DemoMenu.self
                    }
                }

                @section("__DATA_CONST,__debug_menu_kit")
                @used
                private nonisolated static let _debug_menu_item: @convention(c) () -> UnsafeRawPointer = {
                    unsafeBitCast(_DebugMenuRegistration.self, to: UnsafeRawPointer.self)
                }
            }
            """,
            macros: testMacros,
            testModuleName: module
        )
    }
}
