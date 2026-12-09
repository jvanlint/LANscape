import SwiftUI

/// One SSID with its network, bands, security and client count.
struct WiFiNetworkRow: View {
    let network: WiFiNetworkSummary

    private var status: RowStatus {
        switch network.status {
        case .healthy: .ok
        case .unused: .inactive
        case .struggling: .warning
        }
    }

    var body: some View {
        ListRow(
            symbol: "wifi",
            tint: network.isSegmented ? .purple : .blue,
            title: network.name,
            subtitle: network.detail,
            value: network.clientCount.formatted(),
            detail: network.clientCount == 1 ? String(localized: "client") : String(localized: "clients"),
            status: status
        )
    }
}
