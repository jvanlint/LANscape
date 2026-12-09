import Foundation

enum LatencyRange: String, CaseIterable, Identifiable {
    case day, week
    var id: Self { self }
    var title: String { self == .day ? String(localized: "24 h") : String(localized: "7 days") }
}
