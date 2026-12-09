import SwiftUI

/// 2.4 GHz channels 1, 6 and 11 (plus any other in use) with their access points.
struct TwoFourGHzChannelRow: View {
    let accessPoints: [UniFiDevice]
    let overlaps: [ChannelOverlap]
    let colors: [String: Color]

    var body: some View {
        let radios = accessPoints.compactMap { ap in ap.radio(.ghz24).map { (ap, $0) } }
        let channels = Set([1, 6, 11] + radios.map(\.1.channel)).sorted()
        let clashing = Set(overlaps.filter { $0.band == .ghz24 }.flatMap { [$0.first.id, $0.second.id] })
        VStack(alignment: .leading, spacing: 6) {
            Text("2.4 GHz · 20 MHz").font(.caption).foregroundStyle(.secondary)
            HStack(spacing: 4) {
                ForEach(channels, id: \.self) { channel in
                    let here = radios.filter { $0.1.channel == channel }.map(\.0)
                    HStack(spacing: 3) {
                        Text("\(channel)").font(.caption2).foregroundStyle(.secondary).frame(minWidth: 14)
                        ForEach(here) { ap in
                            // Same-channel neighbours share politely, so only the first gets a colour.
                            AccessPointChip(name: ap.shortName, color: ap.id == here.first?.id ? colors[ap.id] ?? .blue : .gray)
                        }
                    }
                    .padding(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(here.contains { clashing.contains($0.id) } ? AnyShapeStyle(.orange.opacity(0.12)) : AnyShapeStyle(.fill.quinary),
                                in: .rect(cornerRadius: 6))
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }
}
