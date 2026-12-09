import SwiftUI

/// Routes between onboarding, connection states and the selected tab.
struct PopoverContent: View {
    @Environment(NetworkStore.self) private var store
    let connection: ConnectionState
    @Binding var tab: PopoverTab

    var body: some View {
        switch connection {
        case .notConfigured:
            OnboardingView()
        case .connecting:
            ProgressView("Connecting to \(store.config.host)…")
                .controlSize(.small)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
        case .failed(let error) where store.live == nil:
            ConnectionErrorView(error: error)
        case .connected, .failed:
            VStack(spacing: Tokens.sectionSpacing) {
                if let error = store.error, let updated = store.lastSuccess {
                    Callout(style: .warning, title: String(localized: "Showing data from \(Format.time(updated))"), message: error.localizedDescription)
                }
                switch tab {
                case .overview: OverviewTab(tab: $tab)
                case .internet: InternetTab()
                case .wifi: WiFiTab()
                case .clients: ClientsTab()
                case .events: EventsTab()
                }
            }
        }
    }
}
