import SwiftUI

struct EventsTab: View {
    @Environment(NetworkStore.self) private var store
    @Environment(\.calendar) private var calendar
    @State private var filter = EventFilter.all

    var body: some View {
        VStack(spacing: Tokens.sectionSpacing) {
            HStack(spacing: 6) {
                ForEach(EventFilter.allCases) { option in
                    FilterChip(title: option.title, isSelected: filter == option) { filter = option }
                }
                Spacer(minLength: 0)
            }
            if let history = store.history {
                EventSummary(history: history)
                EventTimeline(days: days(from: history))
            } else {
                ProgressView().controlSize(.small).padding(.vertical, 30)
            }
        }
    }

    /// Notable events from the last week, grouped by day, newest first.
    private func days(from history: HistorySnapshot) -> [EventDay] {
        let weekAgo = Date.now.addingTimeInterval(-7 * 86_400)
        let events = history.notableEvents.filter { $0.date > weekAgo && filter.matches($0) }.prefix(60)
        return Dictionary(grouping: events) { calendar.startOfDay(for: $0.date) }
            .map { EventDay(date: $0.key, title: Format.dayHeader($0.key, calendar: calendar), events: $0.value) }
            .sorted { $0.date > $1.date }
    }
}

#Preview {
    ScrollView { EventsTab().padding(Tokens.contentPadding) }
        .frame(width: Tokens.popoverWidth, height: 640)
        .environment(PreviewData.store)
}
