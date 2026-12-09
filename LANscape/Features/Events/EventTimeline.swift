import SwiftUI

/// Events grouped under day headings.
struct EventTimeline: View {
    let days: [EventDay]

    var body: some View {
        if days.isEmpty {
            RowGroup {
                ContentUnavailableView("Nothing notable", systemImage: "checkmark.circle",
                                       description: Text("No events in the last 7 days."))
            }
        } else {
            ForEach(days) { day in
                SectionHeader(title: day.title)
                RowGroup {
                    ForEach(day.events) { EventRow(event: $0) }
                }
            }
        }
    }
}
