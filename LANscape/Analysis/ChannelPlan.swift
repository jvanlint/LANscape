import Foundation

/// Channel arithmetic for 2.4, 5 and 6 GHz.
nonisolated enum ChannelPlan {
    /// 80 MHz blocks shown on the 5 GHz channel map (block start channel).
    static let fiveGHzBlocks80 = [36, 52, 100, 116, 132, 149]

    private static let fiveGHzStarts: [Int: [Int]] = [
        40: [36, 44, 52, 60, 100, 108, 116, 124, 132, 140, 149, 157, 165, 173],
        80: [36, 52, 100, 116, 132, 149, 165],
        160: [36, 100, 149],
    ]

    /// The 20 MHz channel numbers a radio occupies at its channel width.
    static func occupied(band: Band, channel: Int, width: Int) -> [Int] {
        let count = max(1, width / 20)
        switch band {
        case .ghz24:
            return [channel]
        case .ghz5:
            guard count > 1, let starts = fiveGHzStarts[width],
                  let start = starts.last(where: { $0 <= channel }),
                  channel < start + 4 * count
            else { return [channel] }
            return block(start: start, width: width)
        case .ghz6:
            guard count > 1 else { return [channel] }
            let span = 4 * count
            return block(start: ((channel - 1) / span) * span + 1, width: width)
        }
    }

    /// The 20 MHz channels in a block that starts at `start`.
    static func block(start: Int, width: Int = 80) -> [Int] {
        (0..<max(1, width / 20)).map { start + 4 * $0 }
    }

    static func isDFS(_ channel: Int) -> Bool { (52...144).contains(channel) }

    static func blockLabel(start: Int) -> String {
        isDFS(start) ? String(localized: "\(start) DFS") : "\(start)–\(start + 12)"
    }

    /// The first 80 MHz block no access point's 5 GHz radio touches.
    static func freeFiveGHzBlock(among aps: [UniFiDevice]) -> Int? {
        let used = Set(aps.compactMap { $0.radio(.ghz5) }.flatMap(\.occupiedChannels))
        return fiveGHzBlocks80.first { start in used.isDisjoint(with: block(start: start)) }
    }
}
