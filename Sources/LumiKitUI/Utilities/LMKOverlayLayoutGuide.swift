//
//  LMKOverlayLayoutGuide.swift
//  LumiKit
//

import SnapKit
import UIKit

/// The horizontal space for an overlay. A fold through the overlay moves the whole group
/// to one side. An occlusion elsewhere on the screen leaves the controls in place.
package final class LMKOverlayLayoutGuide: UILayoutGuide {
    private var left: Constraint?
    private var right: Constraint?
    private var insets = UIEdgeInsets.zero

    override package init() {
        super.init()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    package func install(in view: UIView) {
        guard owningView !== view else { return }
        remove()
        view.addLayoutGuide(self)
        snp.makeConstraints { make in
            make.top.bottom.equalTo(view.safeAreaLayoutGuide)
            // Above the overlay's fill priority (999). A narrower window can arrive a pass
            // before the previous pane's insets clear, so allow the guide to yield then.
            left = make.left.equalTo(view.safeAreaLayoutGuide).priority(999.5).constraint
            right = make.right.equalTo(view.safeAreaLayoutGuide).priority(999.5).constraint
        }
    }

    package func remove() {
        guard let owningView else { return }
        snp.removeConstraints()
        owningView.removeLayoutGuide(self)
        left = nil
        right = nil
        insets = .zero
    }

    /// Pass the overlay's vertical span in the owning view's coordinates during layout.
    package func update(for regions: LMKScene.ReservedRegions, from top: CGFloat, to bottom: CGFloat) {
        guard !regions.divisions.isEmpty || !regions.occlusions.isEmpty || insets != .zero else { return }
        guard let safe = owningView?.safeAreaLayoutGuide.layoutFrame, !safe.isEmpty else { return }
        let minY = max(top, safe.minY)
        let band = CGRect(x: safe.minX, y: minY, width: safe.width, height: max(0, min(safe.maxY, bottom) - minY))
        // The host owns vertical placement. Even a partial overlap must leave the entire
        // height clear, so only consider panes that fit the overlay from top to bottom.
        let obstacles = (regions.divisions + regions.occlusions).compactMap { region -> CGRect? in
            let overlap = band.intersection(region)
            guard !overlap.isEmpty, overlap.width < band.width else { return nil }
            return CGRect(x: overlap.minX, y: minY, width: overlap.width, height: band.height)
        }
        let pane = LMKScene.ReservedRegions(occlusions: obstacles).largestPane(in: band)
        let next = pane.isEmpty ? UIEdgeInsets.zero : UIEdgeInsets(top: 0, left: pane.minX - safe.minX, bottom: 0, right: safe.maxX - pane.maxX)
        guard next != insets else { return }
        insets = next
        left?.update(offset: next.left)
        right?.update(offset: -next.right)
    }
}
