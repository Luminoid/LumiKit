//
//  LMKRefreshControlTests.swift
//  LumiKit
//

import Testing
import UIKit
@testable import LumiKitUI

@MainActor
struct LMKRefreshControlTests {
    private func makeScrollView() -> UIScrollView {
        UIScrollView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
    }

    private func pull(_ distance: CGFloat, on scrollView: UIScrollView, control: LMKRefreshControl) {
        scrollView.contentOffset = CGPoint(x: 0, y: -scrollView.adjustedContentInset.top - distance)
        control.updatePullProgress(scrollView: scrollView)
    }

    // MARK: - Installation

    @Test
    func `The ring starts hidden and empty`() {
        let control = LMKRefreshControl()

        #expect(!control.isRefreshing)
        #expect(!control.isAnimatingRefresh)
        #expect(!control.hasPendingEndRefresh)
        #expect(control.ringView.isHidden)
        #expect(!control.ringView.isAccessibilityElement)
        #expect(control.ringLayer.strokeEnd == 0)
        #expect(control.ringLayer.animation(forKey: "spin") == nil)
    }

    @Test
    func `Installing tracks the scroll view but a programmatic offset cannot trigger refresh`() throws {
        let scrollView = makeScrollView()
        var refreshes = 0
        let control = LMKRefreshControl.install(on: scrollView, style: .init(pullThreshold: 80)) { refreshes += 1 }

        if scrollView.traitCollection.userInterfaceIdiom == .mac {
            #expect(control == nil)
            return
        }
        let installed = try #require(control)
        #expect(scrollView.refreshControl === installed)
        #expect(installed.attachedScrollView === scrollView)

        scrollView.contentOffset = CGPoint(x: 0, y: -120)
        #expect(installed.ringView.isHidden)
        #expect(installed.ringLayer.strokeEnd == 0)
        #expect(!installed.handleEndDragging(scrollView: scrollView))
        #expect(refreshes == 0)

        installed.handleValueChanged()
        #expect(refreshes == 1)
    }

    @Test
    func `Command-R uses the localized refresh title`() {
        let command = LMKRefreshControl.makeRefreshKeyCommand(action: #selector(UIViewController.lmk_cancelFromKeyCommand))
        #expect(command.input == "r")
        #expect(command.modifierFlags == .command)
        #expect(command.title == LMKRefreshControl.strings.refresh)
    }

    // MARK: - Pull tracking

    @Test
    func `Pull progress is proportional and clamped`() {
        #expect(LMKRefreshControl.pullProgress(offset: 40, threshold: 80) == 0.5)
        #expect(LMKRefreshControl.pullProgress(offset: 200, threshold: 80) == 1)
        #expect(LMKRefreshControl.pullProgress(offset: -10, threshold: 80) == 0)
        #expect(LMKRefreshControl.pullProgress(offset: 10, threshold: 0) == 1)
        #expect(LMKRefreshControl.pullProgress(offset: 0, threshold: 0) == 0)
    }

    @Test
    func `The ring draws from the adjusted top inset and retreats with the pull`() {
        let scrollView = makeScrollView()
        scrollView.contentInset.top = 20
        let control = LMKRefreshControl(style: .init(pullThreshold: 80, haptics: false))

        pull(40, on: scrollView, control: control)
        #expect(control.ringView.isHidden == !LMKAnimation.shouldAnimate)
        if LMKAnimation.shouldAnimate {
            #expect(control.ringLayer.strokeEnd == 0.5)
        }
        pull(120, on: scrollView, control: control)
        if LMKAnimation.shouldAnimate {
            #expect(control.ringLayer.strokeEnd == 1)
        }
        #expect(control.ringLayer.animation(forKey: "spin") == nil)

        pull(20, on: scrollView, control: control)
        if LMKAnimation.shouldAnimate {
            #expect(control.ringLayer.strokeEnd == 0.25)
        }
        #expect(!control.handleEndDragging(scrollView: scrollView), "Retreating below the threshold disarms the release")
        #expect(!control.isAnimatingRefresh)

        pull(0, on: scrollView, control: control)
        #expect(control.ringView.isHidden)
        #expect(control.ringLayer.strokeEnd == 0)
    }

    @Test
    func `Plain scrolling does not redraw an already hidden ring`() {
        let scrollView = makeScrollView()
        let control = LMKRefreshControl()
        control.ringLayer.strokeEnd = 0.5

        scrollView.contentOffset = CGPoint(x: 0, y: 200)
        control.updatePullProgress(scrollView: scrollView)

        #expect(control.ringLayer.strokeEnd == 0.5)
        #expect(control.ringView.isHidden)
    }

    @Test
    func `Releasing at the threshold starts one refresh and a short pull starts none`() {
        let scrollView = makeScrollView()
        let control = LMKRefreshControl(style: .init(pullThreshold: 80, haptics: false))
        var refreshes = 0
        control.onRefresh = { refreshes += 1 }

        pull(40, on: scrollView, control: control)
        #expect(!control.handleEndDragging(scrollView: scrollView))
        #expect(refreshes == 0)

        pull(80, on: scrollView, control: control)
        #expect(control.handleEndDragging(scrollView: scrollView))
        #expect(control.isAnimatingRefresh)
        #expect(!control.handleEndDragging(scrollView: scrollView))
        #expect(refreshes == 1)
    }

    @Test
    func `A refresh UIKit starts mid-drag reports once and waits out the minimum spin`() {
        let scrollView = makeScrollView()
        let control = LMKRefreshControl(style: .init(pullThreshold: 80, minimumSpinDuration: 60, haptics: false))
        var refreshes = 0
        control.onRefresh = { refreshes += 1 }

        pull(140, on: scrollView, control: control)
        // UIKit can send valueChanged without calling beginRefreshing.
        control.handleValueChanged()
        #expect(control.isAnimatingRefresh)
        #expect(control.ringView.isHidden == !LMKAnimation.shouldAnimate)
        #expect(!control.handleEndDragging(scrollView: scrollView))
        #expect(refreshes == 1)

        control.endRefreshing()
        #expect(control.hasPendingEndRefresh)
        control.cancelPendingEndRefresh()
    }

    // MARK: - Refresh state

    @Test
    func `Programmatic refresh respects motion settings and resumes when reattached`() {
        let control = LMKRefreshControl()
        let scrollView = makeScrollView()
        scrollView.refreshControl = control
        let window = LMKThemeTesting.host(scrollView)
        defer { window.isHidden = true }
        var refreshes = 0
        control.onRefresh = { refreshes += 1 }

        control.beginRefreshing()
        #expect(control.isAnimatingRefresh)
        #expect(refreshes == 0)
        #expect(control.ringView.isHidden == !LMKAnimation.shouldAnimate)
        #expect((control.ringLayer.animation(forKey: "spin") != nil) == LMKAnimation.shouldAnimate)

        scrollView.removeFromSuperview()
        #expect(control.ringLayer.animation(forKey: "spin") == nil)
        window.addSubview(scrollView)
        #expect(control.isAnimatingRefresh)
        #expect((control.ringLayer.animation(forKey: "spin") != nil) == LMKAnimation.shouldAnimate)
        #expect(refreshes == 0)
    }

    @Test
    func `A deferred end can be cancelled explicitly or by starting a new refresh`() {
        let control = LMKRefreshControl(style: .init(minimumSpinDuration: 60))

        control.beginRefreshing()
        control.endRefreshing()
        control.endRefreshing()
        #expect(control.hasPendingEndRefresh)
        #expect(control.isAnimatingRefresh)

        control.cancelPendingEndRefresh()
        #expect(!control.hasPendingEndRefresh)
        control.endRefreshing()
        control.beginRefreshing()
        #expect(!control.hasPendingEndRefresh)
        #expect(control.isAnimatingRefresh)
    }

    @Test
    func `Ending without a minimum spin resets the ring for the next pull`() async {
        let scrollView = makeScrollView()
        guard let control = LMKRefreshControl.install(on: scrollView, style: .init(minimumSpinDuration: 0)) else { return }
        for _ in 0 ..< 2 {
            pull(40, on: scrollView, control: control)
            #expect(control.ringView.isHidden == !LMKAnimation.shouldAnimate)
            control.beginRefreshing()
            #expect(control.isAnimatingRefresh)
            control.endRefreshing()
            #expect(!control.hasPendingEndRefresh)
            await LMKWait.until { !control.isAnimatingRefresh }
            #expect(!control.isAnimatingRefresh)
            // UIKit animates through negative offsets while the table settles.
            scrollView.contentOffset.y = -20
            #expect(control.ringView.isHidden)
            #expect(control.ringLayer.animation(forKey: "spin") == nil)
            #expect(control.ringLayer.strokeEnd == 0)
            scrollView.contentOffset = .zero
        }
    }

    // MARK: - Style

    @Test
    func `The instance style overrides the theme before didApplyStyle runs`() {
        var theme = LMKTheme.default
        theme.refreshControl = .init(pullThreshold: 120, size: 64)
        let control = LMKRefreshControl(style: .init(size: 40))
        var applied: LMKRefreshControl.Style?
        control.didApplyStyle = { applied = $0.resolvedStyle }

        control.applyTheme(theme)

        #expect(control.resolvedStyle.pullThreshold == 120)
        #expect(control.resolvedStyle.size == 40)
        #expect(applied == control.resolvedStyle)

        control.style = .defaultValue
        #expect(control.resolvedStyle == control.traitCollection.lmkTheme.refreshControl)
        #expect(applied == control.resolvedStyle)
    }

    @Test
    func `All style fields merge and the ring honors the resolved size and tint`() {
        let style = LMKRefreshControl.Style(pullThreshold: 55, minimumSpinDuration: 3, size: 24, tintColor: .systemPink, haptics: false)
        let control = LMKRefreshControl(style: style)
        control.applyTheme(.default)

        #expect(control.resolvedStyle == style)
        #expect(LMKRefreshControl.Style().merging(style) == style)
        #expect(style.merging(.init()) == style)

        control.frame = CGRect(x: 0, y: 0, width: 200, height: 60)
        control.layoutSubviews()
        #expect(control.ringView.bounds.size == CGSize(width: 24, height: 24))
        #expect(control.ringLayer.path != nil)
        #expect(control.ringLayer.strokeColor == UIColor.systemPink.resolvedColor(with: control.traitCollection).cgColor)
    }

    @Test
    func `The ring resolves its dynamic tint again on appearance changes`() {
        let control = LMKRefreshControl(style: .init(tintColor: .lmk_dynamic(light: .red, dark: .blue)))
        let scrollView = makeScrollView()
        scrollView.refreshControl = control
        let window = LMKThemeTesting.host(scrollView, style: .light)
        defer { window.isHidden = true }
        #expect(control.ringLayer.strokeColor == UIColor.red.cgColor)

        control.traitOverrides.userInterfaceStyle = .dark
        control.updateTraitsIfNeeded()
        #expect(control.ringLayer.strokeColor == UIColor.blue.cgColor)
    }
}
