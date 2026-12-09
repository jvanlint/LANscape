import Foundation

/// Everything the tabs show that has to be worked out from the raw snapshots.
///
/// Computed once per refresh in the store rather than in view bodies, so it
/// runs off the render path and can be unit-tested.
nonisolated struct NetworkInsights: Sendable, Equatable {
    var health: OverallHealth = .connecting
    var overlaps: [ChannelOverlap] = []
    var roamingHotspots: [RoamingHotspot] = []
    var attention: [AttentionItem] = []
    var wifiNetworks: [WiFiNetworkSummary] = []
    var wifiExperience: Int?
    var clientsBelowExperience = 0
    var latencyAlertsThisWeek = 0
    var offlineAlertsThisWeek = 0

    /// Overlaps worth flagging in the UI; 2.4 GHz neighbours sharing a channel are normal.
    var significantOverlaps: [ChannelOverlap] { overlaps.filter { $0.band != .ghz24 } }

    init() {}

    init(live: LiveSnapshot, history: HistorySnapshot?, thresholds: Thresholds, now: Date = .now) {
        health = Analysis.health(live: live, thresholds: thresholds)
        overlaps = Analysis.overlaps(in: live.accessPoints)
        roamingHotspots = Analysis.roamingHotspots(clients: live.clients, history: history, thresholds: thresholds)
        attention = Analysis.attention(clients: live.clients, hotspots: roamingHotspots, thresholds: thresholds)
        wifiExperience = Analysis.wifiExperience(live.clients)
        clientsBelowExperience = live.wirelessClients.count { ($0.satisfaction ?? 100) < thresholds.lowSatisfaction }
        if let history {
            wifiNetworks = Analysis.wifiNetworks(history: history, clients: live.wirelessClients, thresholds: thresholds)
            let weekAgo = now.addingTimeInterval(-7 * 86_400)
            let recent = history.notableEvents.filter { $0.date > weekAgo }
            latencyAlertsThisWeek = recent.count(where: \.isLatencyAlert)
            offlineAlertsThisWeek = recent.count(where: \.isDeviceOffline)
        }
    }
}
