import ServiceManagement
import SwiftUI

/// Console address, API key, refresh cadence and launch at login.
struct ConnectionSettings: View {
    @Environment(NetworkStore.self) private var store
    @AppStorage(PrefKey.refreshSeconds) private var refreshSeconds = 30
    @AppStorage(PrefKey.slowOnBattery) private var slowOnBattery = true

    @State private var host = Preferences.defaults.string(forKey: PrefKey.host) ?? ""
    @State private var site = Preferences.defaults.string(forKey: PrefKey.site) ?? "default"
    @State private var apiKey = ""
    @State private var hasStoredKey = Keychain.apiKey() != nil
    @State private var testState = ConnectionTestState.idle
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var saveError: String?

    private var hasAddress: Bool { UniFiConfig(host: host, site: site, apiKey: "").baseURL != nil }
    private var hasKey: Bool { hasStoredKey || !apiKey.isEmpty }
    private var isDirty: Bool {
        !apiKey.isEmpty
            || host != (Preferences.defaults.string(forKey: PrefKey.host) ?? "")
            || site != (Preferences.defaults.string(forKey: PrefKey.site) ?? "default")
    }

    var body: some View {
        Form {
            Section {
                TextField("Address", text: $host, prompt: Text(verbatim: "192.168.1.1"))
                TextField("Site", text: $site, prompt: Text(verbatim: "default"))
                LabeledContent {
                    SecureField("API key", text: $apiKey, prompt: Text(hasStoredKey ? "Stored in your Keychain" : "Paste your API key"))
                        .labelsHidden()
                } label: {
                    Text("API key")
                    Text(hasStoredKey ? "Stored in your Keychain" : "Not set")
                }
                HStack {
                    ConnectionStatusLabel(testState: testState, saveError: saveError)
                    Spacer()
                    Button("Test", action: test)
                        .disabled(!hasAddress || !hasKey || testState == .testing)
                    Button("Save & Connect", action: save)
                        .buttonStyle(.borderedProminent)
                        .disabled(!isDirty || !hasAddress || !hasKey)
                }
            } header: {
                Text("Console")
            } footer: {
                Text("Create a key in UniFi Network under Settings → Control Plane → Integrations. LANscape only reads data; it never changes your network.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Refresh") {
                Picker("Update every", selection: $refreshSeconds) {
                    Text("15 seconds").tag(15)
                    Text("30 seconds").tag(30)
                    Text("1 minute").tag(60)
                    Text("2 minutes").tag(120)
                    Text("5 minutes").tag(300)
                }
                Toggle("Refresh less often on battery", isOn: $slowOnBattery)
                Toggle("Launch at login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, enabled in setLaunchAtLogin(enabled) }
            }
        }
        .formStyle(.grouped)
    }

    /// The key typed in the field, or the stored one. Read only when needed,
    /// because each Keychain lookup is a round trip to `securityd`.
    private func candidateConfig() -> UniFiConfig {
        UniFiConfig(host: host, site: site, apiKey: apiKey.isEmpty ? (Keychain.apiKey() ?? "") : apiKey)
    }

    private func test() {
        testState = .testing
        let config = candidateConfig()
        Task {
            switch await NetworkStore.test(config) {
            case .success(let detail): testState = .success(detail)
            case .failure(let error): testState = .failure(error.localizedDescription)
            }
        }
    }

    private func save() {
        saveError = nil
        if !apiKey.isEmpty {
            guard Keychain.setAPIKey(apiKey.trimmingCharacters(in: .whitespacesAndNewlines)) else {
                saveError = String(localized: "Couldn't save the API key to your Keychain.")
                return
            }
            apiKey = ""
            hasStoredKey = true
        }
        Preferences.defaults.set(host.trimmingCharacters(in: .whitespaces), forKey: PrefKey.host)
        Preferences.defaults.set(site.isEmpty ? "default" : site, forKey: PrefKey.site)
        testState = .idle
        store.reconnect()
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            saveError = nil
        } catch {
            saveError = String(localized: "Couldn't change launch at login: \(error.localizedDescription)")
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }
}
