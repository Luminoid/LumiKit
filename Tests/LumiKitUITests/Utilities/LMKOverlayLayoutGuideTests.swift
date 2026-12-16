//
//  LMKOverlayLayoutGuideTests.swift
//  LumiKit
//

import Testing
import UIKit
@testable import LumiKitUI

@MainActor
struct LMKOverlayLayoutGuideTests {
    @Test
    func `Overlays use the wider clear pane and recover the whole safe area as the fold opens`() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 720, height: 640))
        let host = UIViewController()
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { window.isHidden = true }
        host.additionalSafeAreaInsets = UIEdgeInsets(top: 20, left: 80, bottom: 20, right: 0)
        let guide = LMKOverlayLayoutGuide()
        guide.install(in: host.view)
        host.view.layoutIfNeeded()
        let safe = host.view.safeAreaLayoutGuide.layoutFrame
        #expect(guide.layoutFrame == safe)

        let division = CGRect(x: 350, y: 0, width: 20, height: 640)
        let camera = CGRect(x: 620, y: 0, width: 100, height: 100)
        let folded = LMKScene.ReservedRegions(divisions: [division], occlusions: [camera])
        guide.update(for: folded, from: 520, to: 600)
        host.view.layoutIfNeeded()
        #expect(guide.layoutFrame.minX == division.maxX)
        #expect(guide.layoutFrame.maxX == safe.maxX)

        // The camera shortens only the upper right pane, so the top overlay prefers the left.
        guide.update(for: folded, from: 90, to: 150)
        host.view.layoutIfNeeded()
        #expect(guide.layoutFrame.minX == safe.minX)
        #expect(guide.layoutFrame.maxX == division.minX)

        guide.update(for: .init(), from: 30, to: 90)
        host.view.layoutIfNeeded()
        #expect(guide.layoutFrame == safe)
        guide.remove()
        #expect(guide.owningView == nil)
    }
}
