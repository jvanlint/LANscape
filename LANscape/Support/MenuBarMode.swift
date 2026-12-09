import Foundation

nonisolated enum MenuBarMode: String, CaseIterable, Identifiable, Sendable {
    case latency, throughput, iconOnly
    var id: String { rawValue }
    var label: String {
        switch self {
        case .latency: String(localized: "Latency")
        case .throughput: String(localized: "Throughput")
        case .iconOnly: String(localized: "Icon only")
        }
    }
}
