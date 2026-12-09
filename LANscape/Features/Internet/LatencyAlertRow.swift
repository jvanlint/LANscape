import SwiftUI

/// One latency alert, with packet loss and upload load from that hour.
struct LatencyAlertRow: View {
    let alert: NetworkEvent
    let bucket: ActivityPoint?

    private var severity: RowStatus { (alert.latencyPeak ?? 0) >= 80 ? .critical : .warning }

    private var context: String {
        guard let bucket else {
            return String(localized: "To \(alert.parameter("WAN_SLA_SERVER") ?? String(localized: "your health-check server"))")
        }
        let loss = (bucket.avgPacketLossPct ?? 0) > 0
            ? String(localized: "\(Format.percent(bucket.avgPacketLossPct ?? 0)) loss")
            : String(localized: "No packet loss")
        return String(localized: "\(loss) · your upload peaked at \(Format.bitrate(bucket.maxTxRateBps ?? 0))")
    }

    var body: some View {
        ListRow(
            symbol: "bell",
            tint: severity.color,
            title: Format.dayAndTime(alert.date),
            subtitle: context,
            value: alert.latencyPeak.map { String(localized: "\($0) ms") },
            valueStatus: severity,
            detail: String(localized: "peak")
        )
    }
}
