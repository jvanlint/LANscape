import SwiftUI

/// 6 GHz radios and their channels; hidden when no AP has 6 GHz.
struct SixGHzChannelRow: View {
    let accessPoints: [UniFiDevice]
    let overlaps: [ChannelOverlap]
    let colors: [String: Color]

    var body: some View {
        let radios = accessPoints.compactMap { ap in ap.radio(.ghz6).map { (ap, $0) } }
        if !radios.isEmpty {
            let clashing = Set(overlaps.filter { $0.band == .ghz6 }.flatMap { [$0.first.id, $0.second.id] })
            VStack(alignment: .leading, spacing: 6) {
                Text("6 GHz · \(radios.map(\.1.width).max() ?? 160) MHz").font(.caption).foregroundStyle(.secondary)
                HStack(spacing: 4) {
                    ForEach(radios, id: \.0.id) { ap, radio in
                        HStack(spacing: 3) {
                            Text("\(radio.channel)").font(.caption2).foregroundStyle(.secondary)
                            AccessPointChip(name: ap.shortName, color: colors[ap.id] ?? .blue)
                        }
                        .padding(3)
                        .frame(maxWidth: .infinity)
                        .background(clashing.contains(ap.id) ? AnyShapeStyle(.orange.opacity(0.12)) : AnyShapeStyle(.fill.quinary),
                                    in: .rect(cornerRadius: 6))
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
    }
}
