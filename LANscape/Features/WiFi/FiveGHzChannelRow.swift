import SwiftUI

/// 5 GHz as 80 MHz blocks, each listing the access points inside it.
struct FiveGHzChannelRow: View {
    let accessPoints: [UniFiDevice]
    let colors: [String: Color]

    var body: some View {
        let radios = accessPoints.compactMap { ap in ap.radio(.ghz5).map { (ap, $0) } }
        let width = radios.map(\.1.width).max() ?? 80
        VStack(alignment: .leading, spacing: 6) {
            Text("5 GHz · \(width) MHz").font(.caption).foregroundStyle(.secondary)
            HStack(alignment: .top, spacing: 4) {
                ForEach(blocks(for: radios.map(\.1)), id: \.self) { start in
                    let block = Set(ChannelPlan.block(start: start))
                    let here = radios.filter { !block.isDisjoint(with: $0.1.occupiedChannels) }.map(\.0)
                    ChannelColumn(label: ChannelPlan.blockLabel(start: start), accessPoints: here, colors: colors)
                }
            }
        }
    }

    /// The standard 80 MHz blocks, plus any block a radio uses outside them.
    private func blocks(for radios: [RadioInfo]) -> [Int] {
        var blocks = ChannelPlan.fiveGHzBlocks80
        for radio in radios where !blocks.contains(where: { ($0...($0 + 12)).contains(radio.channel) }) {
            blocks.append(radio.channel)
        }
        return blocks.sorted()
    }
}
