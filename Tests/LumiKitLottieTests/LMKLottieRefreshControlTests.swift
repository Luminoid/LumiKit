//
//  LMKLottieRefreshControlTests.swift
//  LumiKit
//

import LumiKitLottie
import Testing
import UIKit

/// Existing clients can keep importing only the compatibility product.
@MainActor
struct LMKLottieRefreshControlTests {
    @Test
    func `The old name installs a styled refresh control on a table view`() throws {
        let table = UITableView()
        let style = LMKLottieRefreshControl.Style(pullThreshold: 72, minimumSpinDuration: 0, size: 32, tintColor: .purple, haptics: false)
        var refreshes = 0

        let control = LMKLottieRefreshControl.install(on: table, style: style) { refreshes += 1 }

        if table.traitCollection.userInterfaceIdiom == .mac {
            #expect(control == nil)
            return
        }
        let installed = try #require(control)
        #expect(table.refreshControl === installed)
        #expect(installed.attachedScrollView === table)
        #expect(installed.resolvedStyle == style)
        table.contentOffset = CGPoint(x: 0, y: -table.adjustedContentInset.top - 80)
        installed.updatePullProgress(scrollView: table)
        #expect(installed.handleEndDragging(scrollView: table))
        #expect(refreshes == 1)
        installed.endRefreshing()
    }

    @Test
    func `The old name supports the keyboard shortcut and custom strings`() {
        let strings = LMKLottieRefreshControl.Strings(refresh: "Reload")
        let command = LMKLottieRefreshControl.makeRefreshKeyCommand(action: #selector(UIRefreshControl.beginRefreshing), strings: strings)
        #expect(command.input == "r")
        #expect(command.modifierFlags == .command)
        #expect(command.title == "Reload")
    }
}
