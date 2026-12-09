import SwiftUI

struct WiFiTab: View {
    @Environment(NetworkStore.self) private var store
    @AppStorage(PrefKey.dismissedSuggestions) private var dismissedRaw = ""

    var body: some View {
        if let live = store.live {
            let insights = store.insights
            let dismissed = Set(dismissedRaw.split(separator: "\n").map(String.init))
            VStack(spacing: Tokens.sectionSpacing) {
                ChannelMap(accessPoints: live.accessPoints, overlaps: insights.overlaps)
                ForEach(insights.significantOverlaps.filter { !dismissed.contains($0.id) }) { overlap in
                    OverlapSuggestion(overlap: overlap, accessPoints: live.accessPoints, onDismiss: dismiss)
                }
                if !insights.wifiNetworks.isEmpty {
                    SectionHeader(title: String(localized: "Wi-Fi networks"))
                    RowGroup {
                        ForEach(insights.wifiNetworks) { WiFiNetworkRow(network: $0) }
                    }
                }
                if let top = insights.roamingHotspots.first {
                    RoamingCard(hotspot: top, others: insights.roamingHotspots.count - 1)
                }
            }
        }
    }

    private func dismiss(_ overlap: ChannelOverlap) {
        var dismissed = Set(dismissedRaw.split(separator: "\n").map(String.init))
        dismissed.insert(overlap.id)
        dismissedRaw = dismissed.sorted().joined(separator: "\n")
    }
}

#Preview {
    ScrollView { WiFiTab().padding(Tokens.contentPadding) }
        .frame(width: Tokens.popoverWidth, height: 640)
        .environment(PreviewData.store)
}
