import SwiftUI

/// Which access points transmit where. On 5 GHz each column is an 80 MHz
/// block, so two APs in one column share airtime even if their channel
/// numbers differ.
struct ChannelMap: View {
    let accessPoints: [UniFiDevice]
    let overlaps: [ChannelOverlap]

    var body: some View {
        let significant = overlaps.count { $0.band != .ghz24 }
        let colors = Dictionary(uniqueKeysWithValues: accessPoints.enumerated().map { ($1.id, APPalette.color(for: $0)) })
        Card {
            HStack {
                Text("Channel map").font(Typography.cardTitle)
                Spacer()
                Text(significant == 0 ? String(localized: "No overlaps") : inflect("^[\(significant) overlap](inflect: true)"))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(significant == 0 ? .green : .orange)
            }
            FiveGHzChannelRow(accessPoints: accessPoints, colors: colors)
            TwoFourGHzChannelRow(accessPoints: accessPoints, overlaps: overlaps, colors: colors)
            SixGHzChannelRow(accessPoints: accessPoints, overlaps: overlaps, colors: colors)
        }
    }
}
