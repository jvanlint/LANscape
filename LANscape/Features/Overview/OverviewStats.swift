import SwiftUI

/// The 2×2 grid of clients, devices, Wi-Fi experience and recent alerts.
struct OverviewStats: View {
    let live: LiveSnapshot
    let insights: NetworkInsights

    var body: some View {
        let wireless = live.wirelessClients.count
        let offline = live.offlineDevices.count
        let below = insights.clientsBelowExperience
        Grid(horizontalSpacing: Tokens.gridSpacing, verticalSpacing: Tokens.gridSpacing) {
            GridRow {
                StatTile(label: String(localized: "Clients"), value: live.clients.count.formatted(),
                         detail: String(localized: "\(wireless) Wi-Fi · \(live.clients.count - wireless) wired"))
                StatTile(label: String(localized: "UniFi devices"), value: "\(live.devices.count - offline) / \(live.devices.count)",
                         detail: offline == 0 ? String(localized: "All online") : String(localized: "\(offline) offline"),
                         detailStyle: offline == 0 ? nil : .warning)
            }
            GridRow {
                StatTile(label: String(localized: "Wi-Fi experience"),
                         value: insights.wifiExperience.map { (Double($0) / 100).formatted(.percent) } ?? "–",
                         detail: below == 0 ? String(localized: "Every client 80% or better") : inflect("^[\(below) client](inflect: true) below 80%"),
                         detailStyle: below == 0 ? nil : .warning)
                StatTile(label: String(localized: "Alerts · 7 days"),
                         value: (insights.latencyAlertsThisWeek + insights.offlineAlertsThisWeek).formatted(),
                         detail: String(localized: "\(insights.latencyAlertsThisWeek) latency · \(insights.offlineAlertsThisWeek) offline"))
            }
        }
    }
}
