import MachO
import XCTest
@testable import DebugMenuKit

@MainActor
final class DebugMenuKitTests: XCTestCase {
    func testImageFilterSkipsOnlySharedCacheImages() {
        let cached = UInt32(MH_DYLIB_IN_CACHE)
        let flags = UInt32(MH_DYLDLINK | MH_TWOLEVEL)
        XCTAssertTrue(DebugMenuItemScanner.shouldScanImage(flags: 0))
        XCTAssertTrue(DebugMenuItemScanner.shouldScanImage(flags: flags))
        XCTAssertFalse(DebugMenuItemScanner.shouldScanImage(flags: cached))
        XCTAssertFalse(DebugMenuItemScanner.shouldScanImage(flags: cached | flags))
    }

    func testNodeMaintainsParentAndFlattenedOrder() {
        let child = DebugMenuNode(title: "Child", identifier: "child")
        let root = DebugMenuNode(title: "Root", identifier: "root", children: [child])

        XCTAssertTrue(child.parent === root)
        XCTAssertEqual(root.flattened().map(\.identifier), ["root", "child"])
        XCTAssertEqual(child.pathTitles, ["Child"])
    }
}

// Deliberately declare Z before A. Titles must not affect registration or display order.
private enum ZFeature {
    @DebugMenuEntry
    struct Menu: DebugMenuItem {
        var menu: [DebugMenuNode] {
            DebugMenuGroup("共享", identifier: "order.shared") {
                DebugMenuInfo("替换", identifier: "order.replaced")
                DebugMenuInfo("A", identifier: "order.last")
            }
            DebugMenuInfo("A", identifier: "order.z")
        }
    }
}

private enum AFeature {
    @DebugMenuEntry
    struct Menu: DebugMenuItem {
        var menu: [DebugMenuNode] {
            DebugMenuInfo("Z", identifier: "order.a")
            DebugMenuGroup("Shared", identifier: "order.shared") {
                DebugMenuInfo("Z", identifier: "order.first")
                DebugMenuInfo("原值", identifier: "order.replaced")
                DebugMenuInfo("Beta", identifier: "order.third")
            }
        }
    }
}

extension DebugMenuKitTests {
    func testAutomaticRegistrationOrdersTypesAndPreservesMergedNodePositions() throws {
        DebugMenu.registerAll()
        let nodes = DebugAssistiveTouch.shared.rootNode.children.filter { $0.identifier.hasPrefix("order.") }
        XCTAssertEqual(nodes.map(\.identifier), ["order.a", "order.shared", "order.z"])
        let group = try XCTUnwrap(nodes.first { $0.identifier == "order.shared" })
        XCTAssertEqual(group.title, "Shared")
        XCTAssertEqual(group.children.map(\.title), ["Z", "替换", "Beta", "A"])
        XCTAssertTrue(group.children.allSatisfy { $0.parent === group })
    }
}
