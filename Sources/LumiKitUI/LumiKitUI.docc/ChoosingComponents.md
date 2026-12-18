# Choosing a component

Compare examples by task, then open an API reference to see the screenshot and Swift implementation.

These screenshots show the Example theme on an iPhone 17 running iOS 26.2. To open a page directly, launch LumiKitExample with `-lmk-page` followed by its title. Try `-lmk-page "Pull to Refresh"` to see the native ring.

## Offer a choice

@Row {
    @Column {
        @Image(source: "Chips", alt: "Individual tags in filled, tinted and outlined styles.")

        ``LMKChipView`` labels an item. Use ``LMKChipFlowView`` to wrap a group of tags.
    }
    @Column {
        @Image(source: "Filter-Chip-Bar", alt: "Scrolling rows with single and multiple selection.")

        ``LMKFilterChipBar`` keeps frequently used filters visible above results.
    }
    @Column {
        @Image(source: "Enum-Picker", alt: "A sheet with two selected filters and a Done button.")

        ``LMKEnumPicker`` gives a longer list room to scroll and lets people confirm several choices at once.
    }
}

| Task | Start with |
| --- | --- |
| Perform an action or toggle a favorite | ``LMKButton``, ``LMKButton/isToggle`` |
| Turn a setting on or off | ``LMKSwitch`` |
| Mark a task complete | ``LMKCheckbox``, ``LMKCheckboxCell`` |
| Choose a score or a value on a scale | ``LMKRatingControl``, ``LMKSlider`` |
| Show a few mutually exclusive options | ``LMKSegmentedControl`` |
| Choose a day or range | ``LMKDatePicker`` for a prompt, ``LMKMonthCalendarView`` for a calendar that stays on screen |

## Build a form

Start with ``LMKFormScaffold`` for a scrollable stack that follows the keyboard. Use ``LMKTextField`` for one line, ``LMKTextView`` for growing notes and ``LMKSearchBar`` when input should trigger a search after a pause.

- Add an avatar with ``LMKPhotoButton`` and a read-only identifier with ``LMKCopyableLabel``.
- Dismiss the keyboard on an outside tap with ``UIKit/UIViewController/lmk_dismissKeyboardOnTap()``.
- On wide windows, center the form with ``UIKit/UIView/lmk_pinReadableWidth(in:maxWidth:horizontalInset:)``. Add Save and Cancel shortcuts with ``UIKit/UIViewController/lmk_formKeyCommands(save:cancel:strings:)``.

## Present a collection

@Row {
    @Column {
        @Image(source: "Action-Tile", alt: "Dashboard actions with counts.")

        ``LMKActionTile`` pairs a shortcut with a count.
    }
    @Column {
        @Image(source: "List-Row", alt: "Settings rows with a variety of leading and trailing accessories.")

        ``LMKListRowConfiguration`` describes a row with a symbol, thumbnail or accessory.
    }
    @Column {
        @Image(source: "Detail-Cards", alt: "A plant profile and a care summary on one page.")

        ``LMKDetailPageViewController`` updates individual cards as the model changes.
    }
}

For free-form content, lay out a ``LMKCardView`` yourself. Add ``LMKDividerView`` between sections, ``LMKBadgeView`` for counts and ``LMKMarkdownRenderer`` for formatted text. Use ``LMKHighlightable`` to highlight a custom cell and ``LMKFloatingButton`` for a primary action that stays in reach.

A list can use both edges. Install ``LMKRefreshControl`` at the top to reload data and attach ``LMKOverscrollFooterView`` at the bottom to signal the end. Use ``LMKLoadingStateView`` during the initial load and ``LMKEmptyStateView`` when the completed request returns no results.

## Navigate and present actions

| Task | Start with |
| --- | --- |
| Preserve a navigation stack for each destination | ``LMKTabBarController`` |
| Add a custom bar and keep swipe-back navigation | ``LMKNavigationBar``, ``LMKNavigationController`` |
| Swipe between child controllers or indicate a page position | ``LMKSegmentedPageViewController``, ``LMKPageIndicator`` |
| Show item details beside the selection when space allows | ``UIKit/UISplitViewController/lmk_setInspector(_:preferredWidth:)`` |
| Attach commands or sorting options to a button | ``LMKMenu``, ``LMKSortMenu`` |
| Present a list of actions or a custom form from the bottom | ``LMKActionSheet`` for commands, ``LMKBottomSheetViewController`` for custom content |
| Drill into settings inside a floating panel | ``LMKCardPanelViewController`` hosting ``LMKCardPageViewController`` |

## Give feedback

@Row {
    @Column {
        @Image(source: "Toast", alt: "A brief confirmation floating above the page.")

        ``LMKToast`` confirms a completed action while the user keeps working.
    }
    @Column {
        @Image(source: "Banners", alt: "Persistent status messages with actions and dismiss buttons.")

        ``LMKBannerView`` keeps a message or retry action available.
    }
    @Column {
        @Image(source: "Alerts-Errors", alt: "A rename prompt that waits for Save or Cancel.")

        ``LMKAlert`` asks for a response before the flow continues.
    }
}

Use ``LMKProgressViewController`` for work that blocks the current task and ``LMKTip`` to explain an unfamiliar control. Pair a visible state change with ``LMKHaptics`` or a fade from ``LMKAnimation``.

## Style the screen

Start with ``LMKTheme``, ``LMKColor`` and ``LMKTextStyle``. Compare ``LMKCornerStyle`` and ``LMKShadow`` on card surfaces, or layer ``LMKGlassView`` over a ``LMKGradientView``. The ``UIKit/UIColor`` examples show hex values and adaptive colors. Check ``LMKDevice`` for window measurements and <doc:PlatformSupport> for how layouts adapt across OS versions.

## Work with images and other products

Use ``LMKImage`` to sample colors and ``LMKImage/qrCode(from:size:scale:correctionLevel:)`` to encode text. The following examples live in their own product references on Swift Package Index.

- [LumiKitPhoto](https://swiftpackageindex.com/Luminoid/LumiKit/documentation/lumikitphoto) covers the grid, browser, crop editor, pick-and-crop flow, share preview and image metadata.
- [LumiKitCore](https://swiftpackageindex.com/Luminoid/LumiKit/documentation/lumikitcore/lmkdateformat) compares dates, ranges and clock formats.
- [LumiKitDebug](https://swiftpackageindex.com/Luminoid/LumiKit/documentation/lumikitdebug/lmknetworkhistoryviewcontroller) shows how to inspect captured requests in a debug build.
