import SwiftUI

/// Brings the app forward and opens Settings. Menu bar apps have no Dock icon,
/// so without activating first the window can open behind other apps.
struct OpenSettingsButton: View {
    var title = String(localized: "Open Settings…")
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        Button(title, action: open)
    }

    private func open() {
        NSApplication.shared.activate()
        openSettings()
    }
}
