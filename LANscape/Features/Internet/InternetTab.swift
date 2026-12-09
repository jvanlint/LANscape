import SwiftUI

struct InternetTab: View {
    @Environment(NetworkStore.self) private var store
    @State private var range = LatencyRange.week

    var body: some View {
        let history = store.history
        let points = (range == .day ? history?.latencyDay : history?.latencyWeek) ?? []
        VStack(spacing: Tokens.sectionSpacing) {
            LatencyCard(points: points, range: $range)
            InternetStats(internet: store.live?.internet, history: history, points: points, range: range)
            ServiceLatencyStrip(services: history?.serviceLatencies ?? [])
            LatencyAlertsSection(alerts: history?.latencyAlerts ?? [], hourly: history?.latencyWeek ?? [])
            if let pattern = Analysis.latencyPattern(alerts: history?.latencyAlerts ?? []) {
                Callout(style: .info, message: pattern)
            }
        }
    }
}

#Preview {
    ScrollView { InternetTab().padding(Tokens.contentPadding) }
        .frame(width: Tokens.popoverWidth, height: 640)
        .environment(PreviewData.store)
}
