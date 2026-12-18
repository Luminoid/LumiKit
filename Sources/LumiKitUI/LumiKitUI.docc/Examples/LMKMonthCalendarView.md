# ``LumiKitUI/LMKMonthCalendarView``

## In the Example app

@Row {
    @Column(size: 1) {
        @Image(source: "Month-Calendar", alt: "A monthly calendar with selection modes, colored dots, badges and symbols on individual days.")
    }
    @Column(size: 2) {
        Keep the visible month and selection in your model. Answer `onMonthChangeRequest` with `setVisibleMonth(_:animated:)` and supply decorations for the newly visible days.

        [View the Swift source for Month Calendar](https://github.com/Luminoid/LumiKit/blob/1.1.0/Example/Sources/Examples/Dates/MonthCalendarExample.swift)
    }
}
