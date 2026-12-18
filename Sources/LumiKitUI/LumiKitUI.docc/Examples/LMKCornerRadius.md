# ``LumiKitUI/LMKCornerRadius``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Borders-Radius", alt: "A rounded rectangle, hairline border, outlined capsules, circle and corner radius samples.")
    }
    @Column(size: 2) {
        Omit the width in `lmk_applyBorder(color:)` for a one-pixel outline. Use `.capsule` when the radius should follow the view’s height as text grows.

        [View the Swift source for Borders & Radius](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/Foundations/BorderExample.swift)

        This example also uses ``LMKCornerStyle``.
    }
}
