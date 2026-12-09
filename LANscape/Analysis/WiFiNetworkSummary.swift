import Foundation

/// One SSID with the facts the Wi-Fi tab shows about it.
nonisolated struct WiFiNetworkSummary: Sendable, Identifiable, Equatable {
    nonisolated enum Status: Sendable, Equatable {
        case healthy
        case unused
        case struggling(lowestSatisfaction: Int)
    }

    let id: String
    let name: String
    let bands: [Band]
    let networkName: String?
    let vlan: String?
    let isHidden: Bool
    let supportsWPA3: Bool
    let clientCount: Int
    let status: Status

    var isSegmented: Bool { vlan != nil }

    /// "IoT (VLAN 20) · 2.4 GHz · WPA2/WPA3", or why the network needs attention.
    var detail: String {
        if case .unused = status {
            return String(localized: "Unused · adds beacons on every radio")
        }
        var parts: [String] = []
        if isHidden { parts.append(String(localized: "Hidden")) }
        if let networkName {
            parts.append(vlan.map { String(localized: "\(networkName) (VLAN \($0))") } ?? networkName)
        }
        parts.append(Band.listLabel(bands))
        parts.append(supportsWPA3 ? "WPA2/WPA3" : "WPA2")
        if case .struggling(let lowest) = status {
            parts.append(String(localized: "lowest \(lowest)%"))
        }
        return parts.joined(separator: " · ")
    }
}
