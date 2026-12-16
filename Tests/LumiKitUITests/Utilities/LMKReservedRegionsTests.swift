//
//  LMKReservedRegionsTests.swift
//  LumiKit
//

import Testing
import UIKit
@testable import LumiKitUI

struct LMKReservedRegionsTests {
    private let area = CGRect(x: 10, y: 20, width: 700, height: 600)

    @Test
    func `A partial fold splits only the affected area and the camera frame already includes margins`() {
        let division = CGRect(x: 340, y: -100, width: 20, height: 900)
        let camera = CGRect(x: 650, y: -30, width: 90, height: 80)
        var regions = LMKScene.ReservedRegions(divisions: [division], occlusions: [camera])
        #expect(regions.largestPane(in: area) == CGRect(x: 360, y: 50, width: 350, height: 570))
        regions.divisions = [CGRect(x: -100, y: 270, width: 900, height: 20)]
        #expect(regions.largestPane(in: area) == CGRect(x: 10, y: 290, width: 700, height: 330))
        regions.divisions = []
        regions.occlusions = [area]
        #expect(regions.largestPane(in: area) == .zero)
        regions.occlusions = [CGRect(x: 0, y: 0, width: 10, height: 10)]
        #expect(regions.largestPane(in: area) == area)
    }

    @Test
    func `A floating button moves only as far as needed then returns to its preferred edge`() {
        var regions = LMKScene.ReservedRegions(
            divisions: [CGRect(x: 0, y: 285, width: 720, height: 20)],
            occlusions: [CGRect(x: 625, y: 240, width: 100, height: 55)]
        )
        let center = CGPoint(x: 690, y: 286)
        #expect(regions.nearestCenter(to: center, side: 40, in: area) == CGPoint(x: 690, y: 325))
        regions.divisions = []
        regions.occlusions = []
        #expect(regions.nearestCenter(to: center, side: 40, in: area) == center)
        #expect(regions.nearestCenter(to: .zero, side: 40, in: area) == CGPoint(x: 30, y: 40))
    }

    @Test @MainActor
    func `A detached view has no reserved regions`() {
        let view = UIView(frame: area)
        #expect(view.lmk_reservedRegions == LMKScene.ReservedRegions())
        #expect(view.lmk_reservedRegions.largestPane(in: view.bounds) == view.bounds)
    }

    @Test @MainActor
    func `A toast and banner follow side controls as they move between edges`() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 540, height: 660))
        let host = UIViewController()
        window.rootViewController = host
        window.isHidden = false
        defer { window.isHidden = true }
        let banner = LMKBannerView(status: .info, message: "Syncing")
        let toast = LMKToastView(configuration: .init(status: .success, message: "Saved", duration: .persistent, position: .bottom))
        banner.style.horizontalMargin = 20
        toast.style.horizontalMargin = 20
        banner.show(in: host.view)
        toast.show(in: host.view)
        defer {
            toast.dismiss()
            banner.dismiss()
        }
        for leading in [true, false] {
            host.additionalSafeAreaInsets = UIEdgeInsets(top: 0, left: leading ? 90 : 0, bottom: 0, right: leading ? 0 : 90)
            window.layoutIfNeeded()
            let safe = host.view.safeAreaLayoutGuide.layoutFrame
            for overlay in [banner, toast] as [UIView] {
                #expect(abs(overlay.center.x - safe.midX) < 1)
                #expect(abs(overlay.bounds.width - (safe.width - 40)) < 1)
            }
        }
    }
}
