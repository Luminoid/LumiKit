# ``LumiKitUI/LMKMenu``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Menus", alt: "An open filter menu with Shared checked, a Group By submenu and a disabled Export command.")
    }
    @Column(size: 2) {
        Read the selection from the model when building each section. Toggle a filter to update its checkmark while the menu stays open. The sort example also reverses the active direction.

        [View the Swift source for Menus](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/Navigation/MenusExample.swift)

        This example also uses ``LMKSortMenu``.
    }
}
