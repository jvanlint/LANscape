import SwiftUI

/// What the menu bar item shows next to its icon.
struct MenuBarSettings: View {
    @AppStorage(PrefKey.menuBarMode) private var mode = MenuBarMode.latency

    var body: some View {
        Form {
            Section {
                Picker("Show in the menu bar", selection: $mode) {
                    ForEach(MenuBarMode.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.radioGroup)
            } footer: {
                Text("The dot on the icon always shows overall health: green when all is well, orange for a warning such as high latency or an access point offline, red when the internet or console is unreachable.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
