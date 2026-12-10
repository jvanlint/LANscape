import SwiftUI

@main
struct LANscapeApp: App {
    @State private var store = NetworkStore()
    @State private var updater = AppUpdater()

    var body: some Scene {
        MenuBarExtra {
            PopoverView()
                .environment(store)
                .environment(updater)
        } label: {
            StatusItemLabel(store: store)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .environment(store)
                .environment(updater)
        }
    }
}
