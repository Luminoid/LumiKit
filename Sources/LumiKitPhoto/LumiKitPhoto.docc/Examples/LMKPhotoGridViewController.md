# ``LumiKitPhoto/LMKPhotoGridViewController``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Photo-Grid", alt: "A three-column grid of colored sample images with selection controls and Live Photo badges.")
    }
    @Column(size: 2) {
        Implement `photoGridThumbnail(at:pixelSize:)` when you already have thumbnails. Keep the full image available for the browser to display when the user opens a cell.

        [View the Swift source for Photo Grid](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/Media/PhotoGridExample.swift)
    }
}
