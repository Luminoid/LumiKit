//
//  DeviceDisplayExample.swift
//  LumiKitExample
//

import LumiKitUI
import UIKit

/// Live measurements for the window and for this column of the catalog.
final class DeviceDisplayDetailViewController: DetailViewController {
    private var valueLabels: [String: UILabel] = [:]
    private var rows: [UIStackView] = []

    override func setupStackContent() {
        rows.removeAll()
        valueLabels.removeAll()
        addSectionHeader("Window")
        stackView.addArrangedSubview(UILabel.lmk_make(
            .caption,
            text: "Resize this window, rotate the device or unfold iPhone Duo. Compare the space available to the app with the space inside this page.",
            color: LMKColor.textPrimary
        ))
        addInfoRow(key: "windowSize", title: "Window bounds")
        addInfoRow(key: "windowTier", title: "Window tier")
        addInfoRow(key: "windowClasses", title: "Size classes (width × height)")
        addInfoRow(key: "fold", title: "Active fold")
        addInfoRow(key: "occlusions", title: "System occlusions")

        addDivider()
        addSectionHeader("This page")
        addInfoRow(key: "viewSize", title: "View bounds")
        addInfoRow(key: "screenSizeForView", title: "View tier")
        addInfoRow(key: "sizeClasses", title: "Size classes (width × height)")
        addInfoRow(key: "safeArea", title: "Insets (top, left, bottom, right)")
        addInfoRow(key: "pane", title: "Largest clear area")
        addInfoRow(key: "displayScale", title: "Display scale")
        addInfoRow(key: "hairline", title: "Hairline")
        addInfoRow(key: "cardPadding", title: "Card padding")
        addInfoRow(key: "cellPadding", title: "Cell padding")

        addDivider()
        addSectionHeader("How the tiers work")
        stackView.addArrangedSubview(UILabel.lmk_make(
            .caption,
            text: "Regular width and height give an extraLarge layout. Otherwise, the shorter side determines the tier. "
                + "Up to 375 pt is compact, up to 402 pt is regular, and wider layouts are large.",
            color: LMKColor.textPrimary
        ))
        view.setNeedsLayout()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        refreshValues()
    }

    private func addInfoRow(key: String, title: String) {
        // The parent stack has no width until the scroll stack pins it after setup.
        let row = UIStackView(lmk_axis: .vertical, spacing: LMKSpacing.small)
        let label = UILabel.lmk_make(.body, text: title)
        let value = UILabel.lmk_make(.bodyMedium, text: "…")
        label.numberOfLines = 0
        value.numberOfLines = 0
        value.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        row.addArrangedSubview(label)
        row.addArrangedSubview(value)
        stackView.addArrangedSubview(row)
        rows.append(row)
        valueLabels[key] = value
    }

    private func refreshValues() {
        let traits = view.traitCollection
        if let window = view.window {
            let geometry = LMKScene.geometry(of: window)
            setValue("windowSize", Self.format(geometry.size))
            setValue("windowTier", "\(geometry.screenSize)")
            setValue("windowClasses", "\(Self.name(geometry.horizontalSizeClass)) × \(Self.name(geometry.verticalSizeClass))")
            let regions = geometry.reservedRegions
            let fold = regions.divisions.first.map { $0.height > $0.width ? "Vertical" : "Horizontal" }
            setValue("fold", fold ?? "None")
            setValue("occlusions", "\(regions.occlusions.count)")
        }
        let safe = view.safeAreaLayoutGuide.layoutFrame
        let insets = view.safeAreaInsets
        setValue("viewSize", Self.format(view.bounds.size))
        setValue("screenSizeForView", "\(LMKDevice.screenSize(for: view))")
        setValue("sizeClasses", "\(Self.name(traits.horizontalSizeClass)) × \(Self.name(traits.verticalSizeClass))")
        setValue("safeArea", String(format: "%.0f, %.0f, %.0f, %.0f", insets.top, insets.left, insets.bottom, insets.right))
        setValue("pane", Self.format(view.lmk_reservedRegions.largestPane(in: safe).size))
        setValue("displayScale", String(format: "%.1f×", traits.displayScale))
        setValue("hairline", String(format: "%.3f pt", LMKLayout.hairline(for: view)))
        setValue("cardPadding", String(format: "%.0f pt", traits.lmkTheme.spacing.cardPadding(for: view)))
        setValue("cellPadding", String(format: "%.0f pt", traits.lmkTheme.spacing.cellPaddingVertical(for: view)))

        for row in rows where row.bounds.width > 0 {
            let width = row.arrangedSubviews.reduce(row.spacing) { $0 + $1.sizeThatFits(UIView.layoutFittingExpandedSize).width }
            let stacked = traits.preferredContentSizeCategory.isAccessibilityCategory || width > row.bounds.width
            let axis: NSLayoutConstraint.Axis = stacked ? .vertical : .horizontal
            guard row.axis != axis else { continue }
            row.axis = axis
            row.alignment = stacked ? .fill : .firstBaseline
        }
    }

    private func setValue(_ key: String, _ value: String) {
        guard let label = valueLabels[key], label.text != value else { return }
        label.lmk_setText(value)
    }

    private static func format(_ size: CGSize) -> String {
        String(format: "%.0f × %.0f pt", size.width, size.height)
    }

    private static func name(_ sizeClass: UIUserInterfaceSizeClass) -> String {
        switch sizeClass {
        case .compact: "compact"
        case .regular: "regular"
        default: "unspecified"
        }
    }
}
