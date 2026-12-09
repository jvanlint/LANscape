import SwiftUI

/// Threats blocked, roams and Wi-Fi drops over the count window.
struct EventSummary: View {
    let history: HistorySnapshot

    var body: some View {
        let window = inflect("^[\(HistorySnapshot.countWindowDays) day](inflect: true)")
        HStack(spacing: Tokens.gridSpacing) {
            StatTile(label: String(localized: "Threats blocked"), value: history.threatCount.formatted(), detail: window)
            StatTile(label: String(localized: "Roams"), value: history.roamCount.formatted(), detail: window)
            StatTile(label: String(localized: "Wi-Fi drops"), value: history.wifiDropCount.formatted(), detail: window)
        }
    }
}
