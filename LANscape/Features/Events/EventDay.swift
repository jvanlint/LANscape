import Foundation

/// One day's worth of events in the timeline.
struct EventDay: Identifiable {
    let date: Date
    let title: String
    let events: [NetworkEvent]
    var id: Date { date }
}
