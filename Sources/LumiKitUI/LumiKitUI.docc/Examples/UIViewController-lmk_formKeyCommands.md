# ``LumiKitUI/UIKit/UIViewController/lmk_formKeyCommands(save:cancel:strings:)``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Readable-Width-Key-Commands", alt: "Two inset blocks comparing a pinned width with a layout guide above form shortcut instructions.")
    }
    @Column(size: 2) {
        Use `lmk_pinReadableWidth()` to center content, or constrain it to `lmk_readableWidthGuide` yourself. Return `lmk_formKeyCommands(save:cancel:)` from the controller’s `keyCommands` for Command-Return and Escape.

        [View the Swift source for Readable Width & Key Commands](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/Forms/ReadableWidthExample.swift)

        This example also uses ``UIKit/UIView/lmk_pinReadableWidth(in:maxWidth:horizontalInset:)``.
    }
}
