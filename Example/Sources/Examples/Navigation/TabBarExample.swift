//
//  TabBarExample.swift
//  LumiKitExample
//
//  Tab Bar: lazy roots, badges, adaptive sidebar, prominent tab, and accessory.
//

import LumiKitUI
import UIKit

// MARK: - Tab Bar

final class TabBarDetailViewController: DetailViewController {
    private let sidebarSwitch = TabBarDetailViewController.makeSwitch(label: "Prefer a sidebar in regular windows", isOn: true)
    private let minimizeSwitch = TabBarDetailViewController.makeSwitch(label: "Minimize on scroll")
    private let prominentSwitch = TabBarDetailViewController.makeSwitch(label: "Emphasize Calendar")
    private let opaqueSwitch = TabBarDetailViewController.makeSwitch(label: "Opaque background")

    private static func makeSwitch(label: String, isOn: Bool = false) -> LMKSwitch {
        let toggle = LMKSwitch()
        toggle.accessibilityLabel = label
        toggle.isOn = isOn
        return toggle
    }

    override func setupStackContent() {
        addSectionHeader("LMKTabBarController")
        stackView.addArrangedSubview(UILabel.lmk_make(
            .caption,
            text: "Select a tab, then resize the window or unfold iPhone Duo. A sidebar can appear when both size classes are regular. "
                + "The selection and each tab’s navigation stack stay in place.",
            color: LMKColor.textPrimary
        ))
        stackView.addArrangedSubview(makeRow("Prefer a sidebar in regular windows", sidebarSwitch))
        if #available(iOS 26, *) {
            stackView.addArrangedSubview(makeRow("Minimize on scroll", minimizeSwitch))
        }
        #if compiler(>=6.4)
            if #available(iOS 27, *) {
                stackView.addArrangedSubview(makeRow("Emphasize Calendar", prominentSwitch))
            }
        #endif
        stackView.addArrangedSubview(makeRow("Opaque background (no glass)", opaqueSwitch))
        let present = LMKButton(title: "Present Tab Bar", style: .filled(.primary), target: self, action: #selector(presentTabBar))
        stackView.addArrangedSubview(present)
    }

    private func makeRow(_ title: String, _ control: UIView) -> UIStackView {
        UIStackView(lmk_axis: .horizontal, spacing: LMKSpacing.medium, alignment: .center, arrangedSubviews: [UILabel.lmk_make(.body, text: title), control])
    }

    @objc private func presentTabBar() {
        let style = LMKTabBarController.Style(
            forcesOpaqueBackground: opaqueSwitch.isOn,
            minimizesOnScroll: minimizeSwitch.isOn,
            sidebarPlacement: sidebarSwitch.isOn ? .sidebar : .tabBar,
            prominentTabIdentifier: prominentSwitch.isOn ? "calendar" : nil
        )
        let controller = DemoTabBarController(style: style)
        controller.modalPresentationStyle = .fullScreen
        present(controller, animated: true)
    }
}

private final class DemoTabBarController: LMKTabBarController {
    init(style: Style) {
        super.init(tabs: [
            LMKTab(identifier: "library", title: "Library", systemImage: "books.vertical.fill") { DemoTabRootViewController(name: "Library") },
            LMKTab(identifier: "calendar", title: "Calendar", systemImage: "calendar", badge: .count(3)) { DemoTabRootViewController(name: "Calendar") },
            LMKTab(identifier: "more", title: "More", systemImage: "ellipsis.circle.fill") { DemoTabRootViewController(name: "More") },
        ], style: style)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        let accessory = UILabel.lmk_make(.captionMedium, text: "Tab accessory", color: LMKColor.textSecondary)
        accessory.textAlignment = .center
        setBottomAccessory(accessory)
    }
}

private final class DemoTabRootViewController: LMKScrollStackViewController {
    private let name: String

    init(name: String) {
        self.name = name
        super.init()
        title = name
    }

    override func setupStackContent() {
        addSectionHeader(name)
        stackView.addArrangedSubview(UILabel.lmk_make(
            .caption,
            text: "Each tab loads on first selection. Move the first tab to the end to see the Calendar badge follow its tab."
        ))
        let reorder = LMKButton(title: "Move first tab to end", style: .tinted()) { [weak self] in
            guard let tabBar = self?.tabBarController as? LMKTabBarController, let first = tabBar.identifiers.first else { return }
            tabBar.reorderTabs(identifiers: Array(tabBar.identifiers.dropFirst()) + [first])
        }
        let badge = LMKButton(title: "Toggle Calendar badge", style: .tinted()) { [weak self] in
            guard let tabBar = self?.tabBarController as? LMKTabBarController else { return }
            tabBar.setBadge(tabBar.tab(identifier: "calendar")?.badge == nil ? .dot : nil, for: "calendar")
        }
        let close = LMKButton(title: "Close", style: .filled(.primary)) { [weak self] in
            self?.tabBarController?.dismiss(animated: true)
        }
        for button in [reorder, badge, close] {
            stackView.addArrangedSubview(button)
        }
        for index in 0 ..< 30 {
            stackView.addArrangedSubview(UILabel.lmk_make(.body, text: "Row \(index + 1)"))
        }
    }
}
