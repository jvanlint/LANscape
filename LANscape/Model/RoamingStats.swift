import Foundation

/// One client's roaming over the count window.
nonisolated struct RoamingStats: Sendable, Equatable {
    var count: Int
    /// The two access points it switches between most often.
    var mostCommonPair: (String, String)?
    /// Median signal just before it roamed.
    var typicalSignal: Int?

    static func == (lhs: RoamingStats, rhs: RoamingStats) -> Bool {
        lhs.count == rhs.count
            && lhs.typicalSignal == rhs.typicalSignal
            && lhs.mostCommonPair?.0 == rhs.mostCommonPair?.0
            && lhs.mostCommonPair?.1 == rhs.mostCommonPair?.1
    }

    /// Summarises raw roam events, keyed by client MAC address.
    static func summarise(_ events: [EventDTO]) -> [String: RoamingStats] {
        var counts: [String: Int] = [:]
        var pairs: [String: [[String]: Int]] = [:]
        var signals: [String: [Int]] = [:]

        for event in events {
            guard let mac = event.parameters?["CLIENT"]?.id else { continue }
            counts[mac, default: 0] += 1
            if let from = event.parameters?["DEVICE_FROM"]?.name, let to = event.parameters?["DEVICE_TO"]?.name {
                pairs[mac, default: [:]][[from, to].sorted(), default: 0] += 1
            }
            if let signal = event.parameters?["PREVIOUS_SIGNAL_STRENGTH"]?.name.flatMap({ Int($0) }) {
                signals[mac, default: []].append(signal)
            }
        }

        return counts.reduce(into: [:]) { result, entry in
            let (mac, count) = entry
            let pair = pairs[mac]?.max { $0.value < $1.value }?.key
            let sorted = signals[mac]?.sorted() ?? []
            result[mac] = RoamingStats(
                count: count,
                mostCommonPair: pair.flatMap { $0.count == 2 ? ($0[0], $0[1]) : nil },
                typicalSignal: sorted.isEmpty ? nil : sorted[sorted.count / 2]
            )
        }
    }
}
