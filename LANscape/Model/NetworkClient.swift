import Foundation

/// A device connected to the network, wired or wireless.
nonisolated struct NetworkClient: Sendable, Identifiable, Equatable {
    let id: String
    let name: String
    let ip: String?
    let isWired: Bool
    let ssid: String?
    let apMac: String?
    let apName: String?
    let band: Band?
    let channel: Int?
    let signal: Int?
    let satisfaction: Int?
    let linkRateMbps: Double?
    let wifiGeneration: String?
    /// Combined up + down, bits per second.
    let throughputBps: Double
    let switchName: String?
    let switchPort: Int?

    /// "Living · 5 GHz · Wi-Fi 6 · 480 Mbps", or "Wired · Core Switch port 7".
    var connectionSummary: String {
        if isWired {
            guard let switchName else { return String(localized: "Wired") }
            return switchPort.map { String(localized: "Wired · \(switchName) port \($0)") } ?? String(localized: "Wired · \(switchName)")
        }
        let ap = apName.map { name -> String in
            guard let open = name.lastIndex(of: "("), let close = name.lastIndex(of: ")"), open < close else { return name }
            return String(name[name.index(after: open)..<close])
        }
        return [ap, band?.label, wifiGeneration, linkRateMbps.map(Format.mbps)].compactMap { $0 }.joined(separator: " · ")
    }
}
