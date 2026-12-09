import Charts
import SwiftUI

/// Average latency as an area + line, the alert threshold as a dashed rule,
/// and buckets whose peak crossed it marked and labelled.
struct LatencyChart: View {
    enum Style { case sparkline, day, week }

    let points: [ActivityPoint]
    let threshold: Int
    var style = Style.day

    private var showsLabels: Bool { style != .sparkline }

    /// The three worst buckets over the threshold; more would clutter the chart.
    private var spikes: [ActivityPoint] {
        Array(points.filter { ($0.maxLatencyMs ?? 0) > Double(threshold) }
            .sorted { ($0.maxLatencyMs ?? 0) > ($1.maxLatencyMs ?? 0) }
            .prefix(3))
    }

    private var yMax: Double {
        let peak = max(points.compactMap(\.avgLatencyMs).max() ?? 0, spikes.compactMap(\.maxLatencyMs).max() ?? 0)
        return max(Double(threshold) * 1.5, peak * 1.15)
    }

    var body: some View {
        let spikes = spikes
        Chart {
            ForEach(points) { point in
                if let average = point.avgLatencyMs {
                    AreaMark(x: .value("Time", point.date), y: .value("Latency", average))
                        .foregroundStyle(.linearGradient(colors: [.green.opacity(0.28), .green.opacity(0)], startPoint: .top, endPoint: .bottom))
                        .interpolationMethod(.monotone)
                    LineMark(x: .value("Time", point.date), y: .value("Latency", average))
                        .foregroundStyle(.green)
                        .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                        .interpolationMethod(.monotone)
                }
            }

            RuleMark(y: .value("Alert threshold", threshold))
                .foregroundStyle(.orange.opacity(0.6))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3]))
                .annotation(position: .bottom, alignment: .leading) {
                    if showsLabels {
                        Text("Alert at \(threshold) ms").font(.caption2).foregroundStyle(.orange)
                    }
                }

            ForEach(spikes) { spike in
                if let peak = spike.maxLatencyMs {
                    PointMark(x: .value("Time", spike.date), y: .value("Peak", peak))
                        .foregroundStyle(.orange)
                        .symbolSize(showsLabels ? 36 : 20)
                        .annotation(position: .trailing, spacing: 3) {
                            if showsLabels {
                                Text(Format.milliseconds(peak)).font(Typography.chip).foregroundStyle(.orange)
                            }
                        }
                }
            }
        }
        .chartYScale(domain: 0...yMax)
        .chartYAxis(.hidden)
        .chartXAxis {
            switch style {
            case .sparkline:
                AxisMarks { _ in }
            case .day:
                AxisMarks(values: .stride(by: .hour, count: 6)) { _ in
                    AxisValueLabel(format: .dateTime.hour())
                }
            case .week:
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.abbreviated), centered: false)
                }
            }
        }
        .accessibilityLabel("Internet latency")
        .accessibilityValue(accessibilitySummary(spikes: spikes.count))
    }

    private func accessibilitySummary(spikes: Int) -> String {
        let values = points.compactMap(\.avgLatencyMs)
        guard !values.isEmpty else { return String(localized: "No data") }
        let average = Int(values.reduce(0, +) / Double(values.count))
        return inflect("Average \(average) milliseconds, ^[\(spikes) spike](inflect: true) above \(threshold) milliseconds")
    }
}
