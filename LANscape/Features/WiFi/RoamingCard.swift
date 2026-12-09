import SwiftUI

/// The client that switches access points most often.
struct RoamingCard: View {
    let hotspot: RoamingHotspot
    let others: Int

    private var detail: String {
        var parts = [hotspot.client.name]
        if let (a, b) = hotspot.stats.mostCommonPair { parts.append("\(a) ⇄ \(b)") }
        if let signal = hotspot.stats.typicalSignal ?? hotspot.client.signal { parts.append(String(localized: "\(signal) dBm")) }
        return parts.joined(separator: " · ")
    }

    var body: some View {
        Card {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Frequent roaming").font(Typography.cardTitle)
                    Text(detail).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text("\(Int(hotspot.perDay.rounded()))×").font(Typography.rowValue).monospacedDigit().foregroundStyle(.orange)
                    Text("per day").font(.caption).foregroundStyle(.secondary)
                }
            }
            if others > 0 {
                Text(inflect("^[\(others) more client](inflect: true) also roam more than \(Int(Thresholds().roamsPerDay)) times a day."))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
    }
}
