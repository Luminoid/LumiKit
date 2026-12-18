# ``LumiKitUI/LMKOverscrollFooterView``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Overscroll-Footer", alt: "The last rows pulled upward to reveal an arrow and an end-of-list message.")
    }
    @Column(size: 2) {
        Attach the footer once. Use `onRevealProgress` to track the pull and `onReveal` for work that should run once when the pull crosses the threshold.

        [View the Swift source for Overscroll Footer](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/CardsAndLists/OverscrollFooterExample.swift)
    }
}
