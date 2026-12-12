import Foundation

@MainActor
public extension DebugMenuItem {
    func DebugMenuGroup(
        _ title: String,
        identifier: String = UUID().uuidString,
        subtitle: String? = nil,
        @DebugMenuBuilder children: () -> [DebugMenuNode]
    ) -> DebugMenuNode {
        DebugMenuNode(
            title: title,
            identifier: identifier,
            kind: .group,
            detailText: subtitle,
            children: children()
        )
    }

    func DebugMenuAction(
        _ title: String,
        identifier: String = UUID().uuidString,
        subtitle: String? = nil,
        action: @escaping (DebugMenuNode) -> Void
    ) -> DebugMenuNode {
        DebugMenuNode(
            title: title,
            identifier: identifier,
            kind: .action(action),
            detailText: subtitle
        )
    }

    func DebugMenuInfo(
        _ title: String,
        identifier: String = UUID().uuidString,
        subtitle: String? = nil
    ) -> DebugMenuNode {
        DebugMenuNode(
            title: title,
            identifier: identifier,
            kind: .info,
            detailText: subtitle
        )
    }

    func DebugMenuSwitch(
        _ title: String,
        identifier: String = UUID().uuidString,
        subtitle: String? = nil,
        isOn: @escaping () -> Bool,
        action: @escaping (DebugMenuNode) -> Void
    ) -> DebugMenuNode {
        DebugMenuNode(
            title: title,
            identifier: identifier,
            kind: .toggle(action),
            isOn: isOn(),
            detailText: subtitle,
            isOnProvider: isOn
        )
    }

    func DebugMenuCheckboxGroup<Option: Hashable & CaseIterable>(
        _ title: String,
        identifier: String = UUID().uuidString,
        subtitle: String? = nil,
        options: Option.AllCases = Option.allCases,
        selected: @escaping () -> Set<Option>,
        title optionTitle: @escaping (Option) -> String,
        subtitle optionSubtitle: @escaping (Option) -> String? = { _ in nil },
        onChange: @escaping (Set<Option>) -> Void
    ) -> DebugMenuNode {
        DebugMenuNode(
            title: title,
            identifier: identifier,
            kind: .checkboxGroup,
            detailText: subtitle,
            children: options.map { option in
                DebugMenuNode(
                    title: optionTitle(option),
                    identifier: "\(identifier).\(option)",
                    kind: .checkboxOption { node in
                        var values = selected()
                        if node.isOn {
                            values.insert(option)
                        } else {
                            values.remove(option)
                        }
                        onChange(values)
                    },
                    isOn: selected().contains(option),
                    detailText: optionSubtitle(option),
                    isOnProvider: {
                        selected().contains(option)
                    }
                )
            }
        )
    }

    func DebugMenuSelection<Option: Hashable & CaseIterable>(
        _ title: String,
        identifier: String = UUID().uuidString,
        subtitle: String? = nil,
        options: Option.AllCases = Option.allCases,
        selected: @escaping () -> Option,
        title optionTitle: @escaping (Option) -> String,
        subtitle optionSubtitle: @escaping (Option) -> String? = { _ in nil },
        onChange: @escaping (Option) -> Void
    ) -> DebugMenuNode {
        DebugMenuNode(
            title: title,
            identifier: identifier,
            kind: .selectionGroup,
            detailText: subtitle,
            children: options.map { option in
                DebugMenuNode(
                    title: optionTitle(option),
                    identifier: "\(identifier).\(option)",
                    kind: .selectionOption { _ in
                        onChange(option)
                    },
                    isOn: selected() == option,
                    detailText: optionSubtitle(option),
                    isOnProvider: {
                        selected() == option
                    }
                )
            }
        )
    }
}
