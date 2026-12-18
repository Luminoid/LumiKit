# ``LumiKitUI/LMKToast``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Toast", alt: "A success toast above controls for status messages, undo and persistent notifications.")
    }
    @Column(size: 2) {
        Use `LMKToast.show(.success, "Saved", in: self)` for a short confirmation. For a message that stays until the user acts, keep the handle and dismiss it when the work ends.

        [View the Swift source for Toast](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/Feedback/ToastExample.swift)

        This example also uses ``LMKToastView``.
    }
}
