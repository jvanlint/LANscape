import SwiftUI

/// ISP, live latency, a 24-hour sparkline and current throughput.
struct InternetCard: View {
    let internet: InternetStatus
    let latencyDay: [ActivityPoint]
    @AppStorage(PrefKey.latencyThreshold) private var threshold = 30

    private var latencyStatus: RowStatus {
        if !internet.isUp { return .critical }
        return (internet.latencyMs ?? 0) > threshold ? .warning : .ok
    }

    private var subtitle: String {
        guard let uptime = internet.uptime else { return internet.ispName }
        return String(localized: "\(internet.ispName) · up \(Format.duration(uptime))")
    }

    private var spikeSummary: String {
        let spikes = latencyDay.compactMap(\.maxLatencyMs).filter { $0 > Double(threshold) }
        guard let worst = spikes.max() else { return String(localized: "Last 24 h · no spikes") }
        return inflect("Last 24 h · ^[\(spikes.count) spike](inflect: true) (max \(Int(worst)) ms)")
    }

    var body: some View {
        Card {
            HStack(spacing: 10) {
                IconTile(symbol: "globe", tint: internet.isUp ? .green : .red)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Internet").font(Typography.cardTitle)
                    Text(subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text(internet.isUp ? internet.latencyMs.map { String(localized: "\($0) ms") } ?? "–" : String(localized: "Down"))
                        .font(Typography.metric)
                        .monospacedDigit()
                        .foregroundStyle(latencyStatus.color)
                    Text("latency").font(.caption).foregroundStyle(.secondary)
                }
            }
            if !latencyDay.isEmpty {
                LatencyChart(points: latencyDay, threshold: threshold, style: .sparkline)
                    .frame(height: 34)
            }
            HStack {
                Text("↓ \(Format.bitrate(internet.downloadBps))")
                Text("↑ \(Format.bitrate(internet.uploadBps))")
                Spacer()
                Text(spikeSummary).foregroundStyle(.tertiary)
            }
            .font(.caption)
            .monospacedDigit()
            .foregroundStyle(.secondary)
        }
    }
}
