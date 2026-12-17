# ``LumiKitLottie``

Compatibility names for the native pull-to-refresh control in `LumiKitUI`.

## Overview

Existing apps can keep `import LumiKitLottie` when using the standard ring. ``LMKLottieRefreshControl`` is an alias for `LMKRefreshControl`, and `theme.lottieRefreshControl` reads and writes `theme.refreshControl`. The compatibility product depends only on `LumiKitUI`. It does not download or link the Lottie library.

## Migrate to LumiKitUI

1. Link `LumiKitUI` and replace `import LumiKitLottie` with `import LumiKitUI`.
2. Rename `LMKLottieRefreshControl` to `LMKRefreshControl` and `theme.lottieRefreshControl` to `theme.refreshControl`.
3. Remove the `LumiKitLottie` product from your target once no imports remain.

```swift
import LumiKitUI

let refresh = LMKRefreshControl.install(on: tableView) { [weak self] in
    self?.reload()
}
```

Call `endRefreshing()` when loading finishes. The `onRefresh` callback, manual scroll tracking, and Command-R helper work as before.

## Migrate custom animations

Version 1.1.0 removes custom animation support, including through the compatibility alias. Remove the `animation:` argument from initializers and `install` calls, and remove references to `animation`, `bundledAnimation` and `Timeline`.

If you used `animationView` for view customization, use `ringView` instead. It is a decorative `UIView` that displays the native ring. The control manages its position, size, visibility and animation.

Use `Style.tintColor` for the ring color. Remove `timeline`, `tintKeypath` and `appliesTint` from style declarations. The style still supports `pullThreshold`, `minimumSpinDuration`, `size` and `haptics`. Apps that need a custom animated asset must provide their own refresh control.

## Topics

### Refresh control

- ``LMKLottieRefreshControl``
