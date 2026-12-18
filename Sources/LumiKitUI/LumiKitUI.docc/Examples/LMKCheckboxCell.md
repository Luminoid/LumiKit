# ``LumiKitUI/LMKCheckboxCell``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Checkbox-Cell", alt: "A completed task with a checkmark and struck-through text above two unfinished tasks.")
    }
    @Column(size: 2) {
        Call `setDone(_:animated:)` when configuring a reused cell. Save user edits in `onValueChange` so configuring the cell never writes the value back.

        [View the Swift source for Checkbox Cell](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/CardsAndLists/CheckboxCellExample.swift)
    }
}
