import Foundation

/// Pure functions that turn snapshots into insights. No state, no I/O, so
/// every rule here is covered by unit tests.
nonisolated enum Analysis {
    // MARK: Channels

    static func overlaps(in aps: [UniFiDevice]) -> [ChannelOverlap] {
        var result: [ChannelOverlap] = []
        let online = aps.filter(\.isOnline)
        for band in [Band.ghz5, .ghz6, .ghz24] {
            for (index, a) in online.enumerated() {
                guard let ra = a.radio(band) else { continue }
                for b in online.dropFirst(index + 1) {
                    guard let rb = b.radio(band), clash(ra, rb) else { continue }
                    result.append(ChannelOverlap(band: band, first: a, second: b, firstRadio: ra, secondRadio: rb))
                }
            }
        }
        return result
    }

    /// 2.4 GHz radios on the *same* channel share airtime politely; ones one to
    /// four channels apart overlap without coordinating, which is worse. On
    /// 5 and 6 GHz any shared 20 MHz channel within the radios' widths clashes.
    static func clash(_ a: RadioInfo, _ b: RadioInfo) -> Bool {
        guard a.band == b.band else { return false }
        if a.band == .ghz24 { return (1...4).contains(abs(a.channel - b.channel)) }
        return !Set(a.occupiedChannels).isDisjoint(with: b.occupiedChannels)
    }

    // MARK: Clients

    static func wifiExperience(_ clients: [NetworkClient]) -> Int? {
        let scores = clients.filter { !$0.isWired }.compactMap(\.satisfaction)
        guard !scores.isEmpty else { return nil }
        return Int((Double(scores.reduce(0, +)) / Double(scores.count)).rounded())
    }

    static func roamingHotspots(
        clients: [NetworkClient],
        history: HistorySnapshot?,
        thresholds: Thresholds
    ) -> [RoamingHotspot] {
        guard let history else { return [] }
        let days = Double(HistorySnapshot.countWindowDays)
        let byMac = Dictionary(clients.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        return history.roaming.compactMap { mac, stats in
            let perDay = Double(stats.count) / days
            guard perDay >= thresholds.roamsPerDay, let client = byMac[mac] else { return nil }
            return RoamingHotspot(client: client, perDay: perDay, stats: stats)
        }
        .sorted { $0.perDay > $1.perDay }
    }

    /// Low experience first, then frequent roaming, then weak signal. Each client appears once.
    static func attention(
        clients: [NetworkClient],
        hotspots: [RoamingHotspot],
        thresholds: Thresholds
    ) -> [AttentionItem] {
        var seen = Set<String>()
        var items: [AttentionItem] = []
        func add(_ client: NetworkClient, _ reason: AttentionItem.Reason) {
            guard seen.insert(client.id).inserted else { return }
            items.append(AttentionItem(client: client, reason: reason))
        }
        let wireless = clients.filter { !$0.isWired }
        for client in wireless {
            if let score = client.satisfaction, score < thresholds.lowSatisfaction { add(client, .lowExperience(score)) }
        }
        for hotspot in hotspots { add(hotspot.client, .roaming(perDay: hotspot.perDay)) }
        for client in wireless {
            if let signal = client.signal, signal < thresholds.weakSignalDbm { add(client, .weakSignal(signal)) }
        }
        return items
    }

    /// Clients matching a search, busiest first.
    static func clients(_ clients: [NetworkClient], matching search: String, wired: Bool?) -> [NetworkClient] {
        clients
            .filter { wired == nil || $0.isWired == wired }
            .filter { client in
                search.isEmpty || [client.name, client.ip ?? "", client.id, client.apName ?? "", client.ssid ?? ""]
                    .contains { $0.localizedStandardContains(search) }
            }
            .sorted { $0.throughputBps > $1.throughputBps }
    }

    // MARK: Wi-Fi networks

    static func wifiNetworks(history: HistorySnapshot, clients: [NetworkClient], thresholds: Thresholds) -> [WiFiNetworkSummary] {
        history.wlans.filter { $0.enabled ?? true }.map { wlan in
            let members = clients.filter { $0.ssid == wlan.name }
            let network = history.networks.first { $0.id == wlan.networkconfID }
            let lowest = members.compactMap(\.satisfaction).min()
            let status: WiFiNetworkSummary.Status = if members.isEmpty {
                .unused
            } else if let lowest, lowest < thresholds.lowSatisfaction {
                .struggling(lowestSatisfaction: lowest)
            } else {
                .healthy
            }
            let bandCodes = wlan.wlanBands ?? wlan.wlanBand.map { [$0] } ?? []
            return WiFiNetworkSummary(
                id: wlan.id,
                name: wlan.name,
                bands: bandCodes.compactMap(Band.init(wlanBand:)).sorted(),
                networkName: network?.name,
                vlan: network?.vlan?.value,
                isHidden: wlan.hideSSID ?? false,
                supportsWPA3: wlan.wpa3Support ?? false,
                clientCount: members.count,
                status: status
            )
        }
    }

    // MARK: Health

    static func health(live: LiveSnapshot, thresholds: Thresholds) -> OverallHealth {
        if !live.internet.isUp { return .internetDown }
        switch live.offlineDevices.count {
        case 0: break
        case 1: return OverallHealth(level: .warning, summary: String(localized: "\(live.offlineDevices[0].name) offline"))
        case let count: return OverallHealth(level: .warning, summary: String(localized: "\(count) devices offline"))
        }
        if let latency = live.internet.latencyMs, latency > thresholds.latencyMs {
            return OverallHealth(level: .warning, summary: String(localized: "High latency · \(latency) ms"))
        }
        return OverallHealth(level: .ok, summary: String(localized: "All systems normal"))
    }

    /// Whether most latency spikes happened at night, which points at the ISP.
    static func latencyPattern(alerts: [NetworkEvent], calendar: Calendar = .current) -> String? {
        guard alerts.count >= 3 else { return nil }
        let night = alerts.count { (0..<4).contains(calendar.component(.hour, from: $0.date)) }
        guard Double(night) / Double(alerts.count) >= 0.5 else { return nil }
        return String(localized: "\(night) of \(alerts.count) spikes happened between midnight and 4 am, when your network is usually quiet. That points to your ISP, not your setup.")
    }
}
