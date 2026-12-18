# ``LumiKitUI/LMKSearchBar``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Search-Bar", alt: "Search fields on different backgrounds with an always-visible Cancel action.")
    }
    @Column(size: 2) {
        Use `onTextChange` to filter an in-memory list or `onDebouncedTextChange` for a delayed search. Cancel and Return discard a pending debounced callback.

        [View the Swift source for Search Bar](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/Forms/SearchBarExample.swift)
    }
}
