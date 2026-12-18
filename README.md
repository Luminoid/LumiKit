<p align="center">
  <img src="Example/Resources/Assets.xcassets/AppIcon.appiconset/app_icon.png" width="128" alt="LumiKit">
</p>

# LumiKit

[![CI](https://github.com/Luminoid/LumiKit/actions/workflows/ci.yml/badge.svg)](https://github.com/Luminoid/LumiKit/actions/workflows/ci.yml)
[![Swift Versions](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FLuminoid%2FLumiKit%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/Luminoid/LumiKit)
[![Platforms](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FLuminoid%2FLumiKit%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/Luminoid/LumiKit)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

A UIKit design system and component kit for iOS 18+, iPadOS, and Mac Catalyst, written in Swift 6.2: a value-type theme that re-renders live, a `Style` struct on every component, 60+ components and controls, a photo module, debug tooling, and Foundation utilities. Strings ship in English, Spanish, Simplified Chinese, and Traditional Chinese.

## Products

| Product | Depends on | What it holds |
|---|---|---|
| `LumiKitCore` | Foundation | `LMKLogger`, `LMKDate` and `LMKDateFormat`, `LMKFormat`, `LMKFile`, `LMKConcurrency`, `LMKURLValidator`, Gregorian calendar day and selection types, string and collection extensions |
| `LumiKitUI` | Core, SnapKit | Tokens and the theme, styles, components, controls, pull-to-refresh, lists, navigation, calendar, detail cards, alerts, toasts, share sheet, haptics, animation, utilities, UIKit extensions |
| `LumiKitPhoto` | Core, UI | Photo browser, photo grid, crop editor, pick-and-crop coordinator, share preview, `LMKPhotoMetadata` |
| `LumiKitDebug` | Core, UI | `LMKNetworkLogger` (URLProtocol capture with redaction) and the request inspector; DEBUG builds only |
| `LumiKitLottie` | UI | Compatibility aliases for `LMKRefreshControl` and its theme style |

Link `LumiKitPhoto` only where you show photos, and `LumiKitDebug` only in debug builds. `LumiKitUI` links `LumiKitCore` but does not re-export it: import `LumiKitCore` in files that name its types.

## Screenshots

[Browse the complete Example gallery](docs/Examples.md) for screenshots, Swift source and API links.

| Catalog | Buttons | Chips | Text fields |
|---|---|---|---|
| <img src="docs/images/lumikit_1.png" alt="The Example app's catalog" width="200"> | <img src="docs/images/lumikit_2.png" alt="LMKButton roles in filled and outlined variants" width="200"> | <img src="docs/images/lumikit_3.png" alt="Filled, tinted, outlined, dismissible, and selectable chips" width="200"> | <img src="docs/images/lumikit_4.png" alt="Text fields with icons and validation states" width="200"> |

| List rows | Detail cards | Month calendar | Photo grid |
|---|---|---|---|
| <img src="docs/images/lumikit_5.png" alt="List rows with symbols, thumbnails, badges, and a switch" width="200"> | <img src="docs/images/lumikit_6.png" alt="Detail cards" width="200"> | <img src="docs/images/lumikit_7.png" alt="Month calendar" width="200"> | <img src="docs/images/lumikit_8.png" alt="Photo grid with Live Photo badges" width="200"> |

| Navigation bar | Tab bar | Action sheet | Banners |
|---|---|---|---|
| <img src="docs/images/lumikit_9.png" alt="Navigation bar appearances: automatic, classic, and glass" width="200"> | <img src="docs/images/lumikit_10.png" alt="Tab bar with a badge and the iOS 26 bottom accessory" width="200"> | <img src="docs/images/lumikit_11.png" alt="Action sheet" width="200"> | <img src="docs/images/lumikit_12.png" alt="Inline status banners and banners shown over a screen" width="200"> |

## Requirements

LumiKit supports Swift 6.2 or later, Xcode 26 and 27, iOS 18 and Mac Catalyst 18. `LumiKitCore` and `LumiKitDebug` also build for macOS 15. Newer SDKs enable Liquid Glass, iOS 27 navigation and menu preferences, and iPhone Duo reserved regions on iOS 27.1 or later. The same LumiKit calls work on older systems. See [platform support](docs/PLATFORM.md).

## Installation

```swift
dependencies: [
    .package(url: "https://github.com/Luminoid/LumiKit.git", from: "1.1.1"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "LumiKitUI", package: "LumiKit"),
        .product(name: "LumiKitPhoto", package: "LumiKit"),   // optional
    ]),
]
```

LumiKit 1.1.0 includes [native pull-to-refresh](Sources/LumiKitUI/LumiKitUI.docc/ControlCatalog.md#pull-to-refresh) in `LumiKitUI`. SnapKit is the only third-party dependency.

**Upgrading from 1.0.0?** The standard ring still works through `LumiKitLottie` and `LMKLottieRefreshControl`. Apps that supply a custom Lottie animation or access `animationView` must [migrate before upgrading](Sources/LumiKitLottie/LumiKitLottie.docc/LumiKitLottie.md#migrate-custom-animations). Version 1.1.0 removes those APIs.

If you're upgrading from 0.x, read [docs/MIGRATION-1.0.md](docs/MIGRATION-1.0.md) and run `Scripts/migrate-1.0.sh <your-app> --dry-run`.

## Quick start

```swift
import LumiKitUI

// 1. A theme is a value. Override only what differs; apply it at launch or any time later.
extension LMKTheme {
    static let myApp = LMKTheme(colors: LMKColorTheme(primary: .systemIndigo, secondary: .systemTeal))
}
LMKTheme.apply(.myApp)

// 2. Tokens are dynamic: every LMKColor re-resolves on theme, dark mode, and contrast changes.
view.backgroundColor = LMKColor.backgroundPrimary
let title = UILabel.lmk_make(.h2, text: "Hello")

// 3. Components take a Style; nil fields fall back to the theme.
let save = LMKButton(title: "Save", style: .filled(.primary)) { [weak self] in self?.saveChanges() }
let chip = LMKChipView(text: "Outdoor", style: .outlined.tint(.systemGreen))
chip.onTap = { [weak chip] in chip?.isSelected.toggle() }

// 4. Presenters end in `present(from:)`; installed views end in `show(in:)`.
LMKToast.show(.success, "Saved", in: self)
LMKAlert.presentDeleteConfirmation(from: self, itemName: "Photo", onConfirm: { delete() })
```

App-wide defaults for any component live on the theme (`theme.button.variant = .tinted`), per-instance tweaks on `style`, and anything the Style does not cover in a `didApplyStyle` hook that re-runs on every theme change.

## Logging

`LMKLogger` (in `LumiKitCore`) writes through `os.Logger` under your app's subsystem.

```swift
import LumiKitCore

LMKLogger.configure(subsystem: Bundle.main.bundleIdentifier ?? "com.example.app")
LMKLogger.enableLogStore()                          // optional: an in-memory ring buffer for a debug screen
LMKLogger.entryHandler = { entry in breadcrumbs.add(entry) } // optional: forward every written entry

LMKLogger.notice("Sync finished: \(count) records", category: .data)
LMKLogger.error("Upload failed", private: fileURL.path, error: error, category: .network)
```

- **Six levels**, `debug < info < notice < warning < error < fault`, written at the unified-logging types `os.Logger`'s own methods use: `.debug`, `.info`, `.default`, `.error`, `.error`, `.fault`. Only notice and above are saved on the device, so a line you will need from a user's sysdiagnose is a notice or higher.
- **Runtime threshold.** `LMKLogger.minimumLevel` defaults to `.debug` in DEBUG builds and `.info` otherwise, and can change at any time. Nothing is compiled out. The threshold clamps at `.error`, so errors and faults are always written.
- **Public message, private detail.** The message is public: keep it to static text, codes, ids, counts, dimensions, and type names. Pass user data (URLs, file paths, user content, text shown to the user) as `private:`; it is written as private and redacted in field logs. `messagePrivacy = .private` additionally redacts the message text; the `[File.swift:12] function` prefix is always public.
- **Errors.** Attach them with `error:` instead of interpolating a description. `LMKLogger.describe(_:)` puts the type and case of a Swift enum error, or the NSError domain and code plus the underlying error's, in the public message as `[NSURLErrorDomain -1001 <- NSPOSIXErrorDomain 60]`, and the full description in the private detail.
- **Floods.** `LMKLogger.once(key, level, message)` writes a line once per key until `resetOnce(key)`, for failures on per-frame or polling paths.
- **Other packages' logs.** A package with its own logger can forward its entries into the app's store and handler with `LMKLogger.record(_:)`, which writes nothing to the unified log again and applies no threshold.
- **LumiKit's own lines** use the `LumiKit` category (`LMKLogger.LogCategory.lumiKit`): filter on it in Console or `log stream --predicate 'category == "LumiKit"'`. They reach the log store and the handler with no extra setup, and alerts, `LMKErrorHandler`, and `LMKConcurrency.executeTask` name your call site.

## Example app

`Example/` is a catalog of 69 pages in 12 sections (Foundations, Buttons & Controls, Text Input & Forms, Labels & Indicators, Cards & Lists, Dates, Navigation, Feedback & Status, Sheets & Panels, Photos & Media, Utilities, Debug), with search and a live theme switcher. On wide displays the catalog opens beside **Device & Display**, where you can compare the window and page as you resize or fold. Try **Tab Bar** for adaptive navigation, **Navigation Bar** for scroll behavior and **Menus** for symbol visibility.

Generate it with [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```bash
cd Example && xcodegen generate && open LumiKitExample.xcodeproj
```

It doubles as the accessibility test bed: `-lmk-audit-all -lmk-config <name> -lmk-screenshots <dir>` walks every page, audits truncation, clipping, overlap, 44pt targets, labels, WCAG contrast, and fixed fonts, and writes a screenshot per page; `-lmk-rtl` and `-lmk-theme <name>` cover right-to-left and a second theme.

## Documentation

API reference on the Swift Package Index: [LumiKitCore](https://swiftpackageindex.com/Luminoid/LumiKit/documentation/lumikitcore), [LumiKitUI](https://swiftpackageindex.com/Luminoid/LumiKit/documentation/lumikitui), [LumiKitPhoto](https://swiftpackageindex.com/Luminoid/LumiKit/documentation/lumikitphoto), [LumiKitDebug](https://swiftpackageindex.com/Luminoid/LumiKit/documentation/lumikitdebug), [LumiKitLottie](https://swiftpackageindex.com/Luminoid/LumiKit/documentation/lumikitlottie). `make docs` builds the same archives locally. Open **Choosing a component** in the `LumiKitUI` archive to find an API by task. Illustrated references include a screenshot, a usage note and a link to the Swift implementation in the Example app.

## Build and test

```bash
brew bundle            # swiftlint, swiftformat, xcodegen
make setup-hooks       # pre-commit lint + format
make check             # SwiftLint --strict, SwiftFormat --lint
make build             # iOS Simulator          make build-catalyst   # Mac Catalyst
make test              # iOS Simulator          make test-filter FILTER=LumiKitUITests/LMKButtonTests
make example           # regenerate + build     make example-catalyst # the Example for the Mac idiom
make docs              # DocC archives
make migrate CONSUMER=../MyApp ARGS=--dry-run
```

UIKit targets need the simulator. `make build-host` builds `LumiKitCore` and `LumiKitDebug` natively on macOS.

CI tests code changes with Xcode 26 and treats package warnings as errors. Documentation-only changes run the DocC build. To test with Xcode 27, select **Actions → CI → Run workflow** on GitHub.

## Naming

Public types carry the `LMK` prefix; extension members on UIKit and Foundation types carry `lmk_`. Namespaces are subject nouns (`LMKAnimation`, `LMKImage`, `LMKAlert`), view controllers end in `ViewController`, callbacks are present-tense `on<Event>` closures (`onValueChange` for a value), presenters use `present(from:)` and `show(in:)`, every component has a nested `Style` and `Strings`. The full rule set is in [CONTRIBUTING.md](CONTRIBUTING.md).

## Built with LumiKit

| App | Description |
|---|---|
| [Plantfolio Plus](https://plantfolio.luminoid.dev) | Plant care, watering schedules, collections, and photos for iOS, iPadOS, and Mac |
| [Petfolio](https://petfolio.luminoid.dev) | Pet care, health tracking, vet visits, food inventory for iOS, iPadOS, and Mac |
| [TripDays](https://tripdays.luminoid.dev) | Collaborative travel planner: day-by-day itineraries, maps, shared trips over iCloud, and expense splitting for iOS, iPadOS, and Mac |
| [Metamer](https://metamer.luminoid.dev) | Color-vision camera for iOS: CVD simulation, daltonize filters, true-color naming, and an Ishihara plate generator |

## Related projects

- [Monolith](https://github.com/Luminoid/Monolith): CLI that scaffolds iOS apps, Swift Packages, and Swift CLIs, with LumiKit wiring built in
- Everything else at [luminoid.dev](https://luminoid.dev)

## License and changelog

MIT, see [LICENSE](LICENSE). Release history in [CHANGELOG.md](CHANGELOG.md); security policy in [SECURITY.md](SECURITY.md).
