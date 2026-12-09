import SwiftUI

/// One access point: channels and 2.4 GHz load, or the overlap it's part of.
struct AccessPointRow: View {
    let accessPoint: UniFiDevice
    let overlap: ChannelOverlap?

    private var status: RowStatus {
        if !accessPoint.isOnline { return .critical }
        return overlap == nil ? .ok : .warning
    }

    private var subtitle: String {
        if !accessPoint.isOnline { return String(localized: "Offline") }
        if let overlap {
            return String(localized: "\(overlap.band.label) overlaps \(overlap.other(than: accessPoint).name) (\(overlap.sharedRange))")
        }
        let channels = String(localized: "ch \(Format.channels(accessPoint))")
        guard let busy = accessPoint.radio(.ghz24)?.utilization else { return channels }
        return String(localized: "\(channels) · 2.4 GHz \(busy)% busy")
    }

    var body: some View {
        ListRow(
            symbol: "wifi",
            tint: accessPoint.isOnline ? .blue : .red,
            title: accessPoint.name,
            subtitle: subtitle,
            subtitleStatus: status == .ok ? nil : status,
            value: accessPoint.clientCount.formatted(),
            detail: accessPoint.clientCount == 1 ? String(localized: "client") : String(localized: "clients"),
            status: status
        )
    }
}
