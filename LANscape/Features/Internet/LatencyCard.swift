import SwiftUI

/// Average latency over the chosen range, with the chart.
struct LatencyCard: View {
    let points: [ActivityPoint]
    @Binding var range: LatencyRange
    @AppStorage(PrefKey.latencyThreshold) private var threshold = 30

    private var average: Double? {
        let values = points.compactMap(\.avgLatencyMs)
        return values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
    }

    var body: some View {
        Card {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Latency").font(Typography.cardTitle)
                    Picker("Range", selection: $range) {
                        ForEach(LatencyRange.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .controlSize(.mini)
                    .fixedSize()
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text(average.map { Format.milliseconds($0, fractionDigits: 1) } ?? "–")
                        .font(Typography.metric)
                        .monospacedDigit()
                        .foregroundStyle((average ?? 0) > Double(threshold) ? .orange : .green)
                    Text("average").font(.caption).foregroundStyle(.secondary)
                }
            }
            if points.isEmpty {
                ContentUnavailableView("No history yet", systemImage: "chart.xyaxis.line",
                                       description: Text("Latency history appears after the first few minutes."))
            } else {
                LatencyChart(points: points, threshold: threshold, style: range == .day ? .day : .week)
                    .frame(height: 100)
            }
        }
    }
}
