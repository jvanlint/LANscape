import Foundation

/// A system-log entry with its message already rendered for display.
nonisolated struct NetworkEvent: Sendable, Identifiable, Equatable {
    let id: String
    let key: String
    let category: String
    let subcategory: String?
    let severity: String
    let title: String
    let message: String
    let date: Date
    let parameters: [String: EventParam]

    var kind: EventKind {
        if key.contains("CHANNEL") || (subcategory ?? "").contains("WIFI") { return .wifi }
        switch category {
        case "INTERNET_AND_WAN": return .internet
        case "UNIFI_DEVICES", "SOFTWARE_UPDATES": return .devices
        case "SECURITY": return .security
        case "AUDIT": return .settings
        default: return .other
        }
    }

    func parameter(_ name: String) -> String? { parameters[name]?.name }

    var isLatencyAlert: Bool { key.hasPrefix("ISP_HIGH_LATENCY") }
    var isDeviceOffline: Bool { key.hasPrefix("DEVICE_UNREACHABLE") }
    /// Peak latency reported by a latency alert, in milliseconds.
    var latencyPeak: Int? { parameter("LATENCY").flatMap { Int($0) } }
}
