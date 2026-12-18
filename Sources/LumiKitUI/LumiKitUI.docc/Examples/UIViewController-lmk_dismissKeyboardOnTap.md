# ``LumiKitUI/UIKit/UIViewController/lmk_dismissKeyboardOnTap()``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Keyboard-Dismiss", alt: "UIKit and LumiKit text fields with a button that still receives taps when the keyboard closes.")
    }
    @Column(size: 2) {
        Call `lmk_dismissKeyboardOnReturn()` on each single-line field. Install the tap handler once in `viewDidLoad()` to let a tap outside a field dismiss the keyboard.

        [View the Swift source for Keyboard Dismiss](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/Forms/KeyboardDismissExample.swift)
    }
}
