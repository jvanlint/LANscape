import Foundation

/// Slow-changing history and configuration, refreshed every few minutes.
nonisolated struct HistorySnapshot: Sendable, Equatable {
    let latencyDay: [ActivityPoint]
    let latencyWeek: [ActivityPoint]
    let serviceLatencies: [ServiceLatency]
    let monthlyBytes: Double?
    let capacityDownMbps: Double?
    let capacityUpMbps: Double?
    /// Internet, device, update and settings events from the last 30 days, newest first.
    let notableEvents: [NetworkEvent]
    let newClientEvents: [NetworkEvent]
    /// Keyed by client MAC address.
    let roaming: [String: RoamingStats]
    let threatCount: Int
    let roamCount: Int
    let wifiDropCount: Int
    let wlans: [WLANDTO]
    let networks: [NetworkConfDTO]

    /// Days covered by the roam/threat/drop counts.
    static let countWindowDays = 7

    var latencyAlerts: [NetworkEvent] { notableEvents.filter(\.isLatencyAlert) }
}
