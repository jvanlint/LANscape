import Foundation

/// A UniFi device (gateway, switch or access point) adopted by the console.
nonisolated struct UniFiDevice: Sendable, Identifiable, Equatable, Comparable {
    let id: String
    let name: String
    let model: String
    let kind: Kind
    let isOnline: Bool
    let version: String
    let upgradable: Bool
    let uptime: TimeInterval
    let clientCount: Int
    let radios: [RadioInfo]
    let uplinkMac: String?
    let uplinkPort: Int?

    nonisolated enum Kind: Sendable, Equatable { case gateway, accessPoint, switchDevice, other }

    var isAccessPoint: Bool { kind == .accessPoint }
    func radio(_ band: Band) -> RadioInfo? { radios.first { $0.band == band } }

    /// "U7-Pro-Wall (Living)" → "Living"; names without a parenthesised room are unchanged.
    var shortName: String {
        guard let open = name.lastIndex(of: "("), let close = name.lastIndex(of: ")"), open < close else { return name }
        return String(name[name.index(after: open)..<close])
    }

    static func < (lhs: UniFiDevice, rhs: UniFiDevice) -> Bool {
        lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
    }
}
