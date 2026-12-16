//
//  SceneDelegate.swift
//  LumiKitExample
//
//  Minimal example app demonstrating LumiKit design system, components, and controls.
//

import LumiKitCore
import LumiKitUI
import UIKit

@MainActor
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        // A no-op on iOS; on Mac Catalyst it floors the window size. The title bar stays: the
        // catalog's system navigation bar shows its back button and title there.
        LMKScene.configureMacWindow(for: windowScene, minimumSize: CGSize(width: 600, height: 700), hidesTitleBar: false)
        // The theme was applied once in the AppDelegate; every scene shares it.
        let window = UIWindow(windowScene: windowScene)
        // Let UIKit collapse and restore the same columns when the window moves between displays.
        let catalog = ExampleViewController()
        let navigation = LMKNavigationController(rootViewController: catalog)
        let overview = DeviceDisplayDetailViewController()
        overview.title = "Device & Display"
        let detail = LMKNavigationController(rootViewController: overview)
        let split = UISplitViewController(style: .doubleColumn)
        split.delegate = catalog
        split.preferredDisplayMode = .oneBesideSecondary
        split.setViewController(navigation, for: .primary)
        split.setViewController(detail, for: .secondary)
        window.rootViewController = split
        window.makeKeyAndVisible()
        self.window = window
        // Re-tier layouts when the window resizes (iPad multitasking, Mac window drags, iPhone Duo).
        geometryObservation = LMKDevice.observeScreenSize(of: window) { tier in
            LMKLogger.debug("Screen size tier: \(tier)", category: .ui)
        }
        // Window-level launch options (`-lmk-rtl`) and the scripted sweep, which runs in the first
        // scene only (see ExampleLaunchOptions).
        ExampleSweepRunner.start(ExampleLaunchOptions.current, window: window, split: split)
    }

    private var geometryObservation: LMKSceneGeometryObservation?
}
