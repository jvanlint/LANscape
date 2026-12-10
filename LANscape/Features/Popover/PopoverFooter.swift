import SwiftUI

/// Last-updated time, an update badge, a link to the UniFi web UI, and the app menu.
struct PopoverFooter: View {
    @Environment(NetworkStore.self) private var store
    @Environment(AppUpdater.self) private var updater
    @Environment(\.openSettings) private var openSettings
    @Environment(\.openURL) private var openURL

    var body: some View {
        HStack(spacing: 12) {
            Text(status)
                .font(.caption)
                .foregroundStyle(.tertiary)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let version = updater.pendingVersion {
                UpdateBadge(version: version, action: updater.checkForUpdates)
            } else if store.isConfigured, store.config.webURL != nil {
                Button("Open UniFi ↗", action: openUniFi)
                    .buttonStyle(.link)
                    .font(.caption.weight(.medium))
            }

            Menu("LANscape Options", systemImage: "gearshape") {
                Button("Settings…", action: showSettings).keyboardShortcut(",")
                Button("Refresh Now", action: store.refreshNow).keyboardShortcut("r")
                Button("Check for Updates…", action: updater.checkForUpdates)
                    .disabled(!updater.canCheckForUpdates)
                Divider()
                Button("Quit LANscape", action: quit).keyboardShortcut("q")
            }
            .labelStyle(.iconOnly)
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
        }
        .padding(.leading, 16)
        .padding(.trailing, 14)
        .padding(.vertical, 9)
        .background(.fill.quinary)
        .overlay(alignment: .top) { Divider() }
    }

    private var status: String {
        if store.isRefreshing { return String(localized: "Refreshing…") }
        guard let updated = store.lastSuccess else { return String(localized: "Not connected") }
        return String(localized: "Updated \(Format.time(updated)) · every \(Int(store.refreshInterval)) s")
    }

    private func openUniFi() {
        if let url = store.config.webURL { openURL(url) }
    }

    private func showSettings() {
        NSApplication.shared.activate()
        openSettings()
    }

    private func quit() {
        NSApplication.shared.terminate(nil)
    }
}
