# ``LumiKitUI/LMKTextStyle``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Typography", alt: "Four heading levels followed by body text, captions and italic names.")
    }
    @Column(size: 2) {
        Use `UILabel.lmk_make(.body, text: title)` for a new label or `lmk_apply(.body)` for an existing one. The style carries line spacing and Dynamic Type behavior as well as the font.

        [View the Swift source for Typography](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/Foundations/TypographyExample.swift)

        This example also uses ``LMKTypography``.
    }
}
