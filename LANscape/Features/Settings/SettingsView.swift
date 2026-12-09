import SwiftUI

struct SettingsView: View {
    var body: some View {
        TabView {
            Tab("Connection", systemImage: "network") { ConnectionSettings() }
            Tab("Notifications", systemImage: "bell.badge") { NotificationSettings() }
            Tab("Menu Bar", systemImage: "menubar.rectangle") { MenuBarSettings() }
        }
        .frame(width: 500)
        .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    SettingsView()
        .environment(PreviewData.store)
}
