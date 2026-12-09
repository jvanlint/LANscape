import SwiftUI

/// One event with an icon for its kind and colour for its severity.
struct EventRow: View {
    let event: NetworkEvent

    private var severity: RowStatus? {
        switch event.severity {
        case "HIGH", "VERY_HIGH", "CRITICAL": .critical
        case "MEDIUM": .warning
        default: nil
        }
    }

    private var symbol: String {
        switch event.kind {
        case .internet: "globe"
        case .devices: event.isDeviceOffline ? "exclamationmark.triangle" : "server.rack"
        case .wifi: "wifi"
        case .security: "lock.shield"
        case .settings: "gearshape"
        case .other: "bell"
        }
    }

    private var tint: Color {
        switch event.kind {
        case .settings: .gray
        case .wifi: .blue
        case .internet: severity?.color ?? .green
        default: severity?.color ?? .blue
        }
    }

    var body: some View {
        ListRow(symbol: symbol, tint: tint, title: event.title, subtitle: event.message,
                value: Format.time(event.date), detail: Format.relative(event.date))
            .help(event.message)
    }
}
