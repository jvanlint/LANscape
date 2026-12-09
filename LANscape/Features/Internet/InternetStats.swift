import SwiftUI

/// Speed test results, packet loss and monthly data use.
struct InternetStats: View {
    let internet: InternetStatus?
    let history: HistorySnapshot?
    let points: [ActivityPoint]
    let range: LatencyRange

    private var averageLoss: Double? {
        let losses = points.compactMap(\.avgPacketLossPct)
        return losses.isEmpty ? nil : losses.reduce(0, +) / Double(losses.count)
    }

    var body: some View {
        let loss = averageLoss
        Grid(horizontalSpacing: Tokens.gridSpacing, verticalSpacing: Tokens.gridSpacing) {
            GridRow {
                StatTile(label: String(localized: "Download"), value: internet?.speedTestDownMbps.map(Format.mbps) ?? "–",
                         detail: internet?.speedTestDate.map { String(localized: "Speed test · \(Format.relative($0))") }
                            ?? String(localized: "No speed test yet"))
                StatTile(label: String(localized: "Upload"), value: internet?.speedTestUpMbps.map(Format.mbps) ?? "–",
                         detail: history?.capacityUpMbps.map { String(localized: "Plan: \(Format.mbps($0))") })
            }
            GridRow {
                StatTile(label: String(localized: "Packet loss"), value: loss.map(Format.percent) ?? "–",
                         detail: range == .day ? String(localized: "Last 24 hours") : String(localized: "Last 7 days"),
                         detailStyle: (loss ?? 0) > 1 ? .warning : nil)
                StatTile(label: String(localized: "Data this month"), value: history?.monthlyBytes.map(Format.bytes) ?? "–",
                         detail: String(localized: "Since the 1st"))
            }
        }
    }
}
