//
//  LMKLottieRefreshControl.swift
//  LumiKit
//

import LumiKitUI

/// Compatibility for apps using the original ring. New code can import LumiKitUI directly.
public typealias LMKLottieRefreshControl = LMKRefreshControl

public nonisolated extension LMKTheme {
    /// The same style slot as `refreshControl`.
    var lottieRefreshControl: LMKRefreshControl.Style {
        get { refreshControl }
        set { refreshControl = newValue }
    }
}
