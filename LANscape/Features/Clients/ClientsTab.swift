import SwiftUI

struct ClientsTab: View {
    @Environment(NetworkStore.self) private var store
    @State private var search = ""
    @State private var filter = ClientFilter.all

    var body: some View {
        if let live = store.live {
            let attention = store.insights.attention
            let showsAttention = filter == .attention || (filter == .all && search.isEmpty && !attention.isEmpty)
            VStack(spacing: Tokens.sectionSpacing) {
                ClientSearchField(text: $search, total: live.clients.count)
                ClientFilterBar(selection: $filter, live: live, attentionCount: attention.count)

                if showsAttention {
                    SectionHeader(title: String(localized: "Needs attention"))
                    RowGroup {
                        if attention.isEmpty {
                            ContentUnavailableView("All clients look healthy", systemImage: "checkmark.circle")
                        } else {
                            ForEach(filter == .attention ? attention : Array(attention.prefix(3))) { AttentionRow(item: $0) }
                        }
                    }
                }

                if filter != .attention {
                    let matches = Analysis.clients(live.clients, matching: search, wired: filter.wired)
                    SectionHeader(title: search.isEmpty ? String(localized: "Most active now") : inflect("^[\(matches.count) match](inflect: true)"))
                    RowGroup {
                        if matches.isEmpty {
                            ContentUnavailableView.search(text: search)
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(matches) { ClientRow(client: $0) }
                            }
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    ScrollView { ClientsTab().padding(Tokens.contentPadding) }
        .frame(width: Tokens.popoverWidth, height: 640)
        .environment(PreviewData.store)
}
