# DebugMenuKit

DebugMenuKit 是一个轻量级的 iOS 悬浮调试菜单库。各业务模块可以声明自己的 `DebugMenuItem`，并通过 `@DebugMenuEntry` 自动注册。

## 效果预览

| 悬浮按钮 | 调试菜单 |
| --- | --- |
| <img src="Docs/screenshot1.png" width="260" alt="DebugMenuKit 悬浮按钮"> | <img src="Docs/screenshot2.png" width="260" alt="DebugMenuKit 调试菜单"> |

## 环境要求

- iOS 15.0 或更高版本
- Swift 6.0 或更高版本
- Xcode 26 或更高版本

## 安装

### Swift Package Manager

在 Xcode 中添加本仓库作为 package dependency，并选择 `DebugMenuKit` product。

使用 `@DebugMenuEntry` 的 target 需要在 Swift 编译参数中启用 `-enable-experimental-feature SymbolLinkageMarkers`。

## 基本用法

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

在主线程上下文展示菜单：

```swift
DebugMenu.show()
```

`show()` 会自动调用 `registerAll()`，在已加载的镜像中查找 `@DebugMenuEntry` 注册项，跳过 dyld 共享缓存。需要按条件注册时，可以使用 `DebugMenu.register(NetworkDebugMenu.self)`。

## 菜单节点

- `DebugMenuGroup`：可以嵌套其他节点的分组。
- `DebugMenuAction`：点击后执行的动作。
- `DebugMenuInfo`：只读信息项，可带详情文本。
- `DebugMenuSwitch`：由状态 provider 驱动的开关。
- `DebugMenuSelection`：单选配置组。
- `DebugMenuCheckboxGroup`：多选配置组。

## 0.1.0 菜单顺序与迁移

移除调用中的 `sortOrder:` 参数。将同一入口下的节点按希望展示的顺序声明，单选和多选保留选项顺序。

- `@DebugMenuEntry` 在编译时生成包含模块名、外层类型和菜单类型的排序键。自动注册前按键升序排列一次，同名私有类型按文件 ID 区分。修改标题或切换语言不会改变顺序。
- 手动调用 `DebugMenu.register(_:)` 时按调用顺序追加。外部控制或跨模块合并需要稳定的 `identifier`。
- 同一父节点下，相同 ID 的普通分组合并，后注册的子项追加到已有分组。其他同 ID 节点在原位置由后注册的节点替换。
- 旧版宏生成的入口没有排序键，会在新入口之前按扫描顺序注册。请重新编译各模块以使用新排序规则。

控制 API 返回 `Result`：

```swift
DebugMenu.triggerAction(identifier: "network.clearCache")
DebugMenu.setSwitch(identifier: "network.mockAPI", isOn: true)
DebugMenu.selectOption(identifier: "api.environment.sit")
DebugMenu.setCheckboxOption(identifier: "debug.modules.network", isOn: true)
```

搜索支持标题、可用时的拼音/首字母以及 identifier。

## 从 TKDebugMenu 迁移

修改依赖名称和 import：

```swift
import DebugMenuKit
```

`DebugMenu`、`DebugMenuItem`、`DebugMenuNode` 等主要公开 API 名称保持不变。

## License

DebugMenuKit 使用 MIT License，详见 [LICENSE](LICENSE)。

English documentation: [README.md](README.md)

## 测试与发布

仅支持 SwiftPM，宏从源码编译。运行测试需要 Python 3.11+、Xcode、xcbeautify 和可用的 iOS 模拟器。

```sh
python3 Scripts/test.py macros
python3 Scripts/test.py ios
```

GitHub Actions 在 macOS 上检查宏展开，在 iOS 模拟器上验证自动注册和菜单行为。测试日志和 xcresult 会作为构建产物保留。数字版本标签需通过两组测试才能创建 GitHub Release。
