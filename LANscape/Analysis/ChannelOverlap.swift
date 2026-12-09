import Foundation

/// Two access points whose radios transmit on overlapping channels.
nonisolated struct ChannelOverlap: Sendable, Identifiable, Equatable {
    let band: Band
    let first: UniFiDevice
    let second: UniFiDevice
    let firstRadio: RadioInfo
    let secondRadio: RadioInfo

    /// Stable across refreshes while the same pair stays on the same channels,
    /// so a dismissed suggestion stays dismissed.
    var id: String {
        let pair = [first.id, second.id].sorted().joined(separator: "|")
        return "\(band.rawValue)|\(pair)|\(firstRadio.channel)|\(secondRadio.channel)"
    }

    func involves(_ device: UniFiDevice) -> Bool { first.id == device.id || second.id == device.id }
    func other(than device: UniFiDevice) -> UniFiDevice { first.id == device.id ? second : first }

    /// The channel numbers both radios use, e.g. "36–48".
    var sharedRange: String {
        let shared = Set(firstRadio.occupiedChannels).intersection(secondRadio.occupiedChannels).sorted()
        guard let lo = shared.first, let hi = shared.last else { return "\(firstRadio.channel)" }
        return lo == hi ? "\(lo)" : "\(lo)–\(hi)"
    }

    /// A plain-language fix, preferring the least disruptive change.
    func suggestion(allAccessPoints: [UniFiDevice]) -> String {
        let idle = [(first, firstRadio), (second, secondRadio)].first { $0.1.clients == 0 }
        if let (device, _) = idle {
            let other = other(than: device)
            return String(localized: "\(device.name) has no \(band.label) clients, so turning that radio off frees the airtime for \(other.name).")
        }
        let mover = firstRadio.clients <= secondRadio.clients ? first : second
        guard band == .ghz5 else {
            return String(localized: "Move \(mover.name) to a channel the other access points don't use.")
        }
        if let free = ChannelPlan.freeFiveGHzBlock(among: allAccessPoints) {
            return ChannelPlan.isDFS(free)
                ? String(localized: "Move \(mover.name) to channel \(free) (DFS) so each access point has its own 80 MHz block.")
                : String(localized: "Move \(mover.name) to channel \(free) so each access point has its own 80 MHz block.")
        }
        return String(localized: "Narrow \(mover.name) and its neighbour to 40 MHz so they stop overlapping.")
    }
}
