# DebugMenuKit

DebugMenuKit is a lightweight iOS floating debug menu. Modules declare their own `DebugMenuItem` values and can register them automatically with `@DebugMenuEntry`.

## Preview

| Floating button | Debug menu |
| --- | --- |
| <img src="Docs/screenshot1.png" width="260" alt="DebugMenuKit floating button"> | <img src="Docs/screenshot2.png" width="260" alt="DebugMenuKit menu"> |

## Requirements

- iOS 15.0 or later
- Swift 6.0 or later
- Xcode 26 or later

## Installation

### Swift Package Manager

Add this repository as a package dependency and select the `DebugMenuKit` product.

Targets expanding `@DebugMenuEntry` must enable `-enable-experimental-feature SymbolLinkageMarkers` in their Swift compiler flags.

## Usage

```swift
import DebugMenuKit

@DebugMenuEntry
struct NetworkDebugMenu: DebugMenuItem {
    var menu: [DebugMenuNode] {
        DebugMenuGroup("Network", identifier: "network") {
            DebugMenuAction("Clear Cache", identifier: "network.clearCache") { _ in
                URLCache.shared.removeAllCachedResponses()
            }

            DebugMenuSwitch(
                "Use Mock API",
                identifier: "network.mockAPI",
                isOn: { MockAPI.shared.isEnabled }
            ) { item in
                MockAPI.shared.isEnabled = item.isOn
            }
        }
    }
}
```

Show the menu from the main actor:

```swift
DebugMenu.show()
```

`show()` automatically calls `registerAll()` and discovers `@DebugMenuEntry` registrations in loaded images outside the dyld shared cache. Conditional registrations can use `DebugMenu.register(NetworkDebugMenu.self)`.

## Menu nodes

- `DebugMenuGroup`: a nestable group.
- `DebugMenuAction`: an action invoked when selected.
- `DebugMenuInfo`: a read-only item with optional detail text.
- `DebugMenuSwitch`: a switch backed by a state provider.
- `DebugMenuSelection`: a single-choice option group.
- `DebugMenuCheckboxGroup`: a multiple-choice option group.

## Menu order and migration to 0.1.0

Remove the `sortOrder:` argument. Declare nodes in display order within each entry. Selection and checkbox groups keep their option order.

- `@DebugMenuEntry` generates a key from the module, enclosing types and menu type at compile time. Automatic registration sorts once by ascending key, using the file ID to distinguish same-named private types. Titles and localization do not affect order.
- Manual calls to `DebugMenu.register(_:)` append in call order. Use stable identifiers for external control and cross-module merging.
- Ordinary groups with the same ID under one parent merge by appending new children. Other duplicates replace the existing node in place.
- Entries built with older macros have no key and register first in scan order. Rebuild each module to adopt the new order.

The control APIs return `Result` values:

```swift
DebugMenu.triggerAction(identifier: "network.clearCache")
DebugMenu.setSwitch(identifier: "network.mockAPI", isOn: true)
DebugMenu.selectOption(identifier: "api.environment.sit")
DebugMenu.setCheckboxOption(identifier: "debug.modules.network", isOn: true)
```

Search matches titles, pinyin/initials where available, and identifiers.

## Migration from TKDebugMenu

Change the dependency name and import to:

```swift
import DebugMenuKit
```

The main public API names such as `DebugMenu`, `DebugMenuItem`, and `DebugMenuNode` remain unchanged.

## License

DebugMenuKit is released under the MIT License. See [LICENSE](LICENSE).

中文说明：[README.zh-CN.md](README.zh-CN.md)

## Tests and releases

SwiftPM is the only supported integration. Macros build from source. Tests require Python 3.11+, Xcode, xcbeautify and an available iOS simulator.

```sh
python3 Scripts/test.py macros
python3 Scripts/test.py ios
```

GitHub Actions checks macro expansion on macOS and tests automatic registration and menu behavior on an iOS simulator. Logs and xcresults are uploaded as artifacts. Numeric tags create a GitHub Release after both suites pass.
