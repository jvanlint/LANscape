import SwiftUI

/// The controller's high-latency alerts from the last 30 days.
struct LatencyAlertsSection: View {
    let alerts: [NetworkEvent]
    /// Hourly WAN history, used to describe conditions at the time of each alert.
    let hourly: [ActivityPoint]
    @State private var showsAll = false

    private var actionTitle: String? {
        guard alerts.count > 3 else { return nil }
        return showsAll ? String(localized: "Show fewer") : String(localized: "Show all \(alerts.count)")
    }

    var body: some View {
        SectionHeader(title: String(localized: "Latency alerts · 30 days"), actionTitle: actionTitle, action: toggleShowsAll)
        if alerts.isEmpty {
            RowGroup {
                ContentUnavailableView("No latency alerts", systemImage: "checkmark.circle",
                                       description: Text("Nothing in the last 30 days."))
            }
        } else {
            RowGroup {
                ForEach(showsAll ? alerts : Array(alerts.prefix(3))) { alert in
                    LatencyAlertRow(alert: alert, bucket: bucket(for: alert))
                }
            }
        }
    }

    private func toggleShowsAll() {
        showsAll.toggle()
    }

    private func bucket(for alert: NetworkEvent) -> ActivityPoint? {
        guard let bucket = hourly.last(where: { $0.date <= alert.date }),
              alert.date.timeIntervalSince(bucket.date) < 3600 else { return nil }
        return bucket
    }
}
