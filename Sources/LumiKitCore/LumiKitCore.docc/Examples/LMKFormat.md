# ``LumiKitCore/LMKFormat``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Date-Formatting", alt: "Date, range and relative-day formats with a choice of system, 12-hour or 24-hour time.")
    }
    @Column(size: 2) {
        Compare the same date in the user’s preferred clock format and a fixed format. Use `LMKDateFormat.rangeLabel(start: start, end: end)` for ranges that can have an open end.

        [View the Swift source for Date Formatting](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/Dates/DateFormattingExample.swift)

        This example also uses ``LMKDateFormat``.
    }
}
