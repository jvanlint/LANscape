import SwiftUI

struct OverviewTab: View {
    @Environment(NetworkStore.self) private var store
    @Binding var tab: PopoverTab

    var body: some View {
        if let live = store.live {
            let insights = store.insights
            VStack(spacing: Tokens.sectionSpacing) {
                InternetCard(internet: live.internet, latencyDay: store.history?.latencyDay ?? [])
                OverviewStats(live: live, insights: insights)
                SectionHeader(title: String(localized: "Access points"), actionTitle: String(localized: "Wi-Fi details"), action: showWiFi)
                RowGroup {
                    ForEach(live.accessPoints) { ap in
                        AccessPointRow(accessPoint: ap, overlap: insights.significantOverlaps.first { $0.involves(ap) })
                    }
                }
            }
        }
    }

    private func showWiFi() {
        tab = .wifi
    }
}

#Preview {
    ScrollView { OverviewTab(tab: .constant(.overview)).padding(Tokens.contentPadding) }
        .frame(width: Tokens.popoverWidth, height: 640)
        .environment(PreviewData.store)
}
