import SwiftUI

/// A client with where it's connected, its signal and current traffic.
struct ClientRow: View {
    let client: NetworkClient

    private var isWeak: Bool { (client.signal ?? 0) < Thresholds().weakSignalDbm }

    var body: some View {
        ListRow(
            symbol: client.isWired ? "cable.connector.horizontal" : "laptopcomputer",
            title: client.name,
            subtitle: client.connectionSummary,
            value: client.isWired ? String(localized: "Wired") : client.signal.map { String(localized: "\($0) dBm") },
            valueStatus: isWeak ? .warning : nil,
            detail: client.throughputBps > 1000 ? Format.bitrate(client.throughputBps) : String(localized: "idle"),
            status: isWeak ? .warning : .ok
        )
        .contextMenu {
            if let ip = client.ip { Button("Copy IP Address") { copy(ip) } }
            Button("Copy MAC Address") { copy(client.id) }
        }
    }

    private func copy(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }
}
