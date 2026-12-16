//
//  LMKSceneGeometryTests.swift
//  LumiKit
//

import Testing
import UIKit
@testable import LumiKitUI

@MainActor
struct LMKSceneGeometryTests {
    private func makeWindow(width: CGFloat = 390, height: CGFloat = 844) -> UIWindow {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: width, height: height))
        window.rootViewController = UIViewController()
        window.isHidden = false
        window.layoutIfNeeded()
        return window
    }

    @Test
    func `geometry(of:) reads the window's size, tier, and orientation`() {
        let window = makeWindow()
        let geometry = LMKScene.geometry(of: window)
        #expect(geometry.size == CGSize(width: 390, height: 844))
        #expect(geometry.screenSize == LMKDevice.screenSize(for: window))
        #expect(!geometry.isInteractivelyResizing, "never resizing without a scene")
        #expect(geometry.interfaceOrientation == .unknown, "no scene in the test host")
    }

    @Test
    func `A size class change at constant bounds reaches geometry observers even within one tier`() {
        let window = makeWindow()
        defer { window.isHidden = true }
        window.traitOverrides.horizontalSizeClass = .compact
        window.traitOverrides.verticalSizeClass = .regular
        window.updateTraitsIfNeeded()
        var reports: [LMKScene.Geometry] = []
        let observation = LMKScene.observeGeometry(of: window) { reports.append($0) }
        defer { observation.cancel() }

        window.traitOverrides.verticalSizeClass = .compact
        window.updateTraitsIfNeeded()
        window.layoutIfNeeded()
        #expect(reports.first?.verticalSizeClass == .regular)
        #expect(reports.last?.verticalSizeClass == .compact)
        #expect(reports.first?.size == reports.last?.size)
        #expect(reports.first?.screenSize == reports.last?.screenSize)
        #expect(reports.last?.reservedRegions == window.lmk_reservedRegions)
    }

    @Test
    func `observeGeometry reports once at install and again when the window resizes`() {
        let window = makeWindow()
        var reports: [LMKScene.Geometry] = []
        let observation = LMKScene.observeGeometry(of: window) { reports.append($0) }
        defer { observation.cancel() }

        #expect(reports.count == 1)
        #expect(reports.first?.size == CGSize(width: 390, height: 844))
        #expect(observation.geometry == reports.first)
        #expect(observation.window === window)

        // iOS 27 re-derives a scene-less window's size classes after the layout pass, so the new
        // size and the new tier can arrive as two reports; iOS 26 keeps the size classes.
        window.frame = CGRect(x: 0, y: 0, width: 800, height: 600)
        window.layoutIfNeeded()
        #expect(reports.count >= 2)
        #expect(reports.dropFirst().allSatisfy { $0.size == CGSize(width: 800, height: 600) })
        #expect(observation.geometry == reports.last)

        // The same size again is not a change.
        let settled = reports.count
        window.setNeedsLayout()
        window.layoutIfNeeded()
        #expect(reports.count == settled)
    }

    /// The regression: `deinit` asserted the main actor, so an observation whose last
    /// reference went away on another thread trapped.
    @Test
    func `Releasing the observation off the main actor cancels it without trapping`() async {
        let window = makeWindow()
        let subviewsBefore = window.subviews.count
        let holder = ObservationHolder(LMKScene.observeGeometry(of: window) { _ in })
        #expect(window.subviews.count == subviewsBefore + 1)
        await Task.detached {
            holder.release()
        }.value
        await LMKWait.until { window.subviews.count == subviewsBefore }
        #expect(window.subviews.count == subviewsBefore)
    }

    @Test
    func `cancel detaches the sentinel and stops the callbacks`() {
        let window = makeWindow()
        let subviewsBefore = window.subviews.count
        var reports = 0
        let observation = LMKScene.observeGeometry(of: window) { _ in reports += 1 }
        #expect(window.subviews.count == subviewsBefore + 1)

        observation.cancel()
        #expect(window.subviews.count == subviewsBefore)
        #expect(observation.window == nil)
        window.frame = CGRect(x: 0, y: 0, width: 700, height: 500)
        window.layoutIfNeeded()
        #expect(reports == 1, "only the install report")
    }

    @Test
    func `The sentinel is invisible, non-interactive, and hidden from accessibility`() throws {
        let window = makeWindow()
        let observation = LMKScene.observeGeometry(of: window) { _ in }
        defer { observation.cancel() }
        let sentinel = try #require(window.subviews.first)
        #expect(sentinel.alpha == 0)
        #expect(!sentinel.isUserInteractionEnabled)
        #expect(sentinel.accessibilityElementsHidden)
        #expect(sentinel.frame == window.bounds)
    }

    @Test
    func `observeScreenSize fires only when the tier changes`() {
        let window = makeWindow(width: 390, height: 844)
        // A regular × regular host always classifies as extraLarge, independent of bounds.
        window.traitOverrides.horizontalSizeClass = .compact
        window.updateTraitsIfNeeded()
        defer { window.isHidden = true }
        var tiers: [LMKDevice.ScreenSize] = []
        let observation = LMKDevice.observeScreenSize(of: window) { tiers.append($0) }
        defer { observation.cancel() }
        #expect(tiers == [.regular])

        // Rotation keeps the portrait width, so the tier holds.
        window.frame = CGRect(x: 0, y: 0, width: 844, height: 390)
        window.layoutIfNeeded()
        #expect(tiers == [.regular])

        // A narrower window drops a tier.
        window.frame = CGRect(x: 0, y: 0, width: 320, height: 568)
        window.layoutIfNeeded()
        #expect(tiers == [.regular, .compact])
    }
}

/// Owns the only reference to an observation so a detached task can drop it off the main actor.
private final class ObservationHolder: @unchecked Sendable {
    private var observation: LMKSceneGeometryObservation?

    init(_ observation: LMKSceneGeometryObservation) {
        self.observation = observation
    }

    func release() {
        observation = nil
    }
}
