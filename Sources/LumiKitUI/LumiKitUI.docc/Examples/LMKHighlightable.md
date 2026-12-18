# ``LumiKitUI/LMKHighlightable``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Cell-Highlight", alt: "A rounded card row, a plain table cell and horizontal collection cards.")
    }
    @Column(size: 2) {
        Use `lmk_configureCustomHighlight()` on a plain table cell. For rounded content, forward state changes to `lmk_applyCustomHighlight(highlighted:animated:)`.

        [View the Swift source for Cell Highlight](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/CardsAndLists/HighlightExample.swift)
    }
}
