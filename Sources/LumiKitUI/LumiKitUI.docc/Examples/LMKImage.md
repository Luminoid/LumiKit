# ``LumiKitUI/LMKImage``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Dominant-Color", alt: "Rows of sample images with modal, average and vibrant color swatches.")
    }
    @Column(size: 2) {
        Compare the same image under each strategy. The average blends foreground and background, while the modal color favors the most common color group.

        For a generated image, see the ``LMKImage/qrCode(from:size:scale:correctionLevel:)`` example.

        [View the Swift source for Dominant Color](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/Media/DominantColorExample.swift)
    }
}
