//
//  MenusExample.swift
//  LumiKitExample
//
//  Menus: LMKMenu: choices, toggles, commands, submenus; LMKSortMenu.
//

import LumiKitUI
import UIKit

// MARK: - Menus

final class MenusDetailViewController: DetailViewController {
    private enum Sort: Hashable, CaseIterable { case name, date, kind }
    private enum Layout: Hashable { case list, grid }
    private enum Filter: String, Hashable, CaseIterable { case archived = "Archived", shared = "Shared", flagged = "Flagged" }
    private enum Grouping: String, Hashable, CaseIterable { case none = "None", kind = "Kind", month = "Month" }

    private var sort = Sort.name
    private var direction = LMKSortMenu.Direction.ascending
    private var layout = Layout.list
    private var filters: Set<Filter> = [.shared]
    private var grouping = Grouping.none
    private let sortReadout = UILabel.lmk_make(.body)
    private let optionsReadout = UILabel.lmk_make(.body)

    private lazy var sortMenu = LMKSortMenu.makeMenu(
        sortOptions: [.init(id: Sort.name, title: "Name"), .init(id: .date, title: "Date added"), .init(id: .kind, title: "Kind")],
        layoutOptions: [
            .init(id: Layout.list, title: "List", systemImageName: "list.bullet", imageVisibility: .visible),
            .init(id: .grid, title: "Grid", systemImageName: "square.grid.2x2", imageVisibility: .visible),
        ],
        state: { [weak self] in .init(selectedSort: self?.sort, direction: self?.direction ?? .ascending, selectedLayout: self?.layout) },
        onSelectSort: { [weak self] sort, direction in
            self?.sort = sort
            self?.direction = direction
            self?.updateReadouts()
        },
        onSelectLayout: { [weak self] layout in
            self?.layout = layout
            self?.updateReadouts()
        }
    )

    private lazy var optionsMenu = LMKMenu.make(sections: [
        .multiple(
            title: "Show",
            options: Filter.allCases.map { .init(id: $0, title: $0.rawValue) },
            selected: { [weak self] in self?.filters ?? [] },
            onToggle: { [weak self] filter, isOn in
                if isOn { self?.filters.insert(filter) } else { self?.filters.remove(filter) }
                self?.updateReadouts()
            }
        ),
        .submenu(title: "Group By", systemImageName: "square.stack", imageVisibility: .visible, sections: [
            .single(
                options: Grouping.allCases.map { .init(id: $0, title: $0.rawValue) },
                selected: { [weak self] in self?.grouping },
                onSelect: { [weak self] grouping in
                    self?.grouping = grouping
                    self?.updateReadouts()
                }
            ),
        ]),
        .actions([
            .init(title: "Select Items", systemImageName: "checkmark.circle", imageVisibility: .hidden) { [weak self] in self?.toast("Select Items") },
            .init(title: "Export", subtitle: "Nothing to export yet", systemImageName: "square.and.arrow.up", isEnabled: false) {},
            .init(title: "Delete All", systemImageName: "trash", isDestructive: true) { [weak self] in self?.toast("Delete All") },
        ]),
    ])

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.rightBarButtonItems = [
            LMKMenu.makeBarButtonItem(menu: optionsMenu, systemImageName: "ellipsis", accessibilityLabel: "Options"),
            LMKSortMenu.makeBarButtonItem(menu: sortMenu),
        ]
    }

    override func setupStackContent() {
        addSectionHeader("LMKMenu")
        stackView.addArrangedSubview(UILabel.lmk_make(
            .caption,
            text: "Open Options and toggle a filter. The checkmarks update while the menu stays open. "
                + "On iOS 27, the menu keeps the Group By symbol and hides the Select Items icon to avoid a second checkmark.",
            color: LMKColor.textPrimary
        ))
        stackView.addArrangedSubview(optionsReadout)
        let filterButton = LMKMenu.makeButton(menu: optionsMenu, systemImageName: "line.3.horizontal.decrease", accessibilityLabel: "Options")
        let moreButton = LMKMenu.makeButton(menu: optionsMenu, systemImageName: "ellipsis", accessibilityLabel: "More", style: .ghost(.neutral))
        let titled = LMKButton(title: "Options", style: LMKButton.Style(variant: .tinted, size: .small, showsMenuIndicator: true))
        titled.menu = optionsMenu
        titled.showsMenuAsPrimaryAction = true
        stackView.addArrangedSubview(UIStackView(lmk_axis: .horizontal, spacing: LMKSpacing.medium, alignment: .center, arrangedSubviews: [filterButton, moreButton, titled, UIView()]))

        addDivider()
        addSectionHeader("LMKSortMenu")
        stackView.addArrangedSubview(UILabel.lmk_make(
            .caption,
            text: "Tap the current sort to reverse the arrow without closing the menu. Choose another sort to start in ascending order. "
                + "On iOS 27, the menu asks UIKit to keep the sort arrow and the List and Grid symbols visible.",
            color: LMKColor.textPrimary
        ))
        stackView.addArrangedSubview(sortReadout)
        let sortButton = LMKSortMenu.makeButton(menu: sortMenu, style: .tinted())
        let plainSortButton = LMKSortMenu.makeButton(menu: sortMenu)
        stackView.addArrangedSubview(UIStackView(lmk_axis: .horizontal, spacing: LMKSpacing.medium, alignment: .center, arrangedSubviews: [sortButton, plainSortButton, UIView()]))
        updateReadouts()
    }

    private func updateReadouts() {
        let sortName = switch sort {
        case .name: "Name"
        case .date: "Date added"
        case .kind: "Kind"
        }
        sortReadout.lmk_setText("Sort: \(sortName) \(direction == .ascending ? "↑" : "↓") · Layout: \(layout == .list ? "List" : "Grid")")
        let shown = Filter.allCases.filter(filters.contains).map(\.rawValue).joined(separator: ", ")
        optionsReadout.lmk_setText("Show: \(shown.isEmpty ? "nothing extra" : shown) · Group by: \(grouping.rawValue)")
    }

    private func toast(_ message: String) {
        LMKToast.show(.info, message, in: self)
    }
}
