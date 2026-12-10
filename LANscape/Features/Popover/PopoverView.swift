import SwiftUI

/// The window shown from the menu bar item.
struct PopoverView: View {
    @Environment(NetworkStore.self) private var store
    // The menu bar extra has a single window, so remembering the tab across launches is safe.
    @AppStorage("popover.tab") private var tab = PopoverTab.overview
    @State private var contentHeight = 300.0

    var body: some View {
        let connection = store.connection
        VStack(spacing: 0) {
            PopoverHeader()
            if connection != .notConfigured {
                PopoverTabBar(selection: $tab)
            }
            Divider()
            ScrollView {
                PopoverContent(connection: connection, tab: $tab)
                    .padding(Tokens.contentPadding)
                    .onGeometryChange(for: Double.self) { $0.size.height } action: { contentHeight = $0 }
            }
            .frame(height: min(contentHeight, Tokens.maxContentHeight))
            .scrollBounceBehavior(.basedOnSize)
            PopoverFooter()
        }
        .frame(width: Tokens.popoverWidth)
    }
}

#Preview("Overview") {
    PopoverView()
        .environment(PreviewData.store)
        .environment(AppUpdater(preview: "1.1.0"))
}

#Preview("Not configured") {
    PopoverView()
        .environment(NetworkStore(preview: nil, history: nil, configured: false))
        .environment(AppUpdater(preview: nil))
}
