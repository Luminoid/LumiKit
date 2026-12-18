# ``LumiKitUI/LMKDevice``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Device-Display", alt: "Window and page measurements on an iPhone, including size classes, safe areas and display scale.")
    }
    @Column(size: 2) {
        Compare the page bounds with the window bounds before choosing a layout. On iOS 27.1 or later, check reserved regions when content must fit in one pane. See <doc:PlatformSupport>.

        [View the Swift source for Device & Display](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/Foundations/DeviceDisplayExample.swift)

        This example also uses ``LMKScene``.
    }
}
