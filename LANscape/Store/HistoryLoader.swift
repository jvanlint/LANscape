import Foundation

/// Fetches the slow-changing data: latency history, events, Wi-Fi config.
///
/// Each piece is fetched independently and falls back to its previous value,
/// so one failing endpoint never blanks the whole UI.
nonisolated enum HistoryLoader {
    private static let threatKeys = [
        "THREAT_BLOCKED_V3", "THREAT_BLOCKED_KNOWN_SOURCE_CLIENT", "THREAT_BLOCKED_KNOWN_SOURCE_AND_DESTINATION_CLIENTS",
    ]
    private static let settingsKeys = [
        "MADE_CHANGES_ONE_SETTING_OBJECT", "MADE_CHANGES_MULTIPLE_SETTING_OBJECTS", "GENERATED",
    ]
    private static let notableCategories = ["INTERNET_AND_WAN", "UNIFI_DEVICES", "SOFTWARE_UPDATES"]

    /// Runs off the main actor: event pages can be hundreds of kilobytes.
    @concurrent
    static func load(client: UniFiClient, previous: HistorySnapshot?, now: Date = .now) async -> HistorySnapshot? {
        let week = now.addingTimeInterval(-Double(HistorySnapshot.countWindowDays) * 86_400)
        let month = now.addingTimeInterval(-30 * 86_400)

        async let dayDash = client.dashboard(historySeconds: 86_400)
        async let weekDash = client.dashboard(historySeconds: 604_800)
        async let notable = client.events(since: month, categories: notableCategories, pageSize: 500)
        async let settings = client.events(since: week, keys: settingsKeys, pageSize: 100)
        async let newClients = client.events(since: now.addingTimeInterval(-86_400), keys: ["NEW_WIFI_CLIENT_CONNECTED"], pageSize: 50)
        async let roams = allEvents(client: client, since: week, keys: ["CLIENT_ROAMED_2"])
        async let threats = client.eventCount(since: week, keys: threatKeys)
        async let drops = client.eventCount(since: week, keys: ["CLIENT_DISCONNECTED_WIRELESS_2"])
        async let wlans = client.wlans()
        async let networks = client.networks()

        let day = try? await dayDash
        let weekly = try? await weekDash
        guard day != nil || weekly != nil || previous != nil else { return nil }

        let details = (day ?? weekly)?.wan?.wanDetails
        let wan = details?.first { $0.networkGroup == "WAN" } ?? details?.first

        let notablePage = try? await notable
        let settingsPage = try? await settings
        let notableEvents = notablePage.map { page in
            ((page.data ?? []) + (settingsPage?.data ?? [])).map(Mapper.event).sorted { $0.date > $1.date }
        }

        let roamEvents = try? await roams
        let serviceLatencies = wan?.stats?.serviceLatencies?.compactMap { service in
            service.latency.map { ServiceLatency(name: service.serviceName, milliseconds: $0) }
        }

        return HistorySnapshot(
            latencyDay: latency(day) ?? previous?.latencyDay ?? [],
            latencyWeek: latency(weekly) ?? previous?.latencyWeek ?? [],
            serviceLatencies: serviceLatencies ?? previous?.serviceLatencies ?? [],
            monthlyBytes: wan?.stats?.monthlyBytes ?? previous?.monthlyBytes,
            capacityDownMbps: wan?.isp?.capabilities?.downloadKbps.map { $0 / 1000 } ?? previous?.capacityDownMbps,
            capacityUpMbps: wan?.isp?.capabilities?.uploadKbps.map { $0 / 1000 } ?? previous?.capacityUpMbps,
            notableEvents: notableEvents ?? previous?.notableEvents ?? [],
            newClientEvents: ((try? await newClients)?.data ?? []).map(Mapper.event),
            roaming: roamEvents.map(RoamingStats.summarise) ?? previous?.roaming ?? [:],
            threatCount: (try? await threats) ?? previous?.threatCount ?? 0,
            roamCount: roamEvents?.count ?? previous?.roamCount ?? 0,
            wifiDropCount: (try? await drops) ?? previous?.wifiDropCount ?? 0,
            wlans: (try? await wlans) ?? previous?.wlans ?? [],
            networks: (try? await networks) ?? previous?.networks ?? []
        )
    }

    private static func latency(_ dashboard: DashboardDTO?) -> [ActivityPoint]? {
        dashboard?.wanActivity?.activityByNetworkGroup?["WAN"]?.history.filter { $0.avgLatencyMs != nil }
    }

    /// Pages through matching events, capped at 5 000 to bound memory.
    private static func allEvents(client: UniFiClient, since: Date, keys: [String]) async throws -> [EventDTO] {
        var all: [EventDTO] = []
        for page in 0..<5 {
            let items = try await client.events(since: since, keys: keys, pageSize: 1000, page: page).data ?? []
            all += items
            if items.count < 1000 { break }
        }
        return all
    }
}
