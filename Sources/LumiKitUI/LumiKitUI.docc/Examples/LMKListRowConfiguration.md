# ``LumiKitUI/LMKListRowConfiguration``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "List-Row", alt: "Grouped rows with leading symbols, thumbnails, a checkmark, a badge and a switch.")
    }
    @Column(size: 2) {
        Apply a row with `cell.lmk_applyListRow(row)`. For a switch, reapply the previous configuration if the model rejects a change.

        [View the Swift source for List Row](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/CardsAndLists/ListRowExample.swift)

        This example also uses ``LMKListRowContentView``.
    }
}
