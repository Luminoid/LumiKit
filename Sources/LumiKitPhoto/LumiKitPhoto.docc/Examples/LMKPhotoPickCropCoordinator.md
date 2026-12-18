# ``LumiKitPhoto/LMKPhotoPickCropCoordinator``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Pick-Crop", alt: "A Pick and Crop Photo button above the empty preview and a View Full Screen action.")
    }
    @Column(size: 2) {
        Retain the coordinator through selection and cropping. Store the image and metadata in the save closure, then update the preview in `onSaved`. Keep a ``LMKSinglePhotoViewer`` to open the saved result.

        [View the Swift source for Pick & Crop](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/Media/PickCropExample.swift)
    }
}
