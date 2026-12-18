# ``LumiKitPhoto/LMKPhotoMetadata``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Image-Utilities", alt: "A downsampled image with original dimensions, thumbnail size and sample metadata values.")
    }
    @Column(size: 2) {
        Use the original encoded data when reading metadata. The example creates a thumbnail separately, writes a sample date and location to the source bytes, then reads them back.

        [View the Swift source for Image Utilities](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/Media/ImageUtilitiesExample.swift)
    }
}
