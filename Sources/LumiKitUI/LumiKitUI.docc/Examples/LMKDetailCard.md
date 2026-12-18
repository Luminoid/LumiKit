# ``LumiKitUI/LMKDetailCard``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Detail-Cards", alt: "A plant profile with tags and a second card showing watering dates and a progress bar.")
    }
    @Column(size: 2) {
        Give each card and row a stable identifier. The **Mark Watered** action updates the care details in place, so a change to one value can leave the surrounding cards intact.

        [View the Swift source for Detail Cards](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/CardsAndLists/DetailCardsExample.swift)

        This example also uses ``LMKDetailPageViewController`` and ``LMKDetailCardView``.
    }
}
