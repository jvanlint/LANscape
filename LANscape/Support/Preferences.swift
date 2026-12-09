import Foundation

nonisolated enum Preferences {
    static func register() {
        UserDefaults.standard.register(defaults: [
            PrefKey.site: "default",
            PrefKey.refreshSeconds: 30,
            PrefKey.slowOnBattery: true,
            PrefKey.menuBarMode: MenuBarMode.latency.rawValue,
            PrefKey.notifyLatency: true,
            PrefKey.latencyThreshold: 30,
            PrefKey.notifyLoss: true,
            PrefKey.lossThreshold: 2.0,
            PrefKey.notifyInternetDown: true,
            PrefKey.notifyDeviceOffline: true,
            PrefKey.notifyDFS: true,
            PrefKey.notifyFirmware: true,
            PrefKey.notifyNewClient: false,
            PrefKey.quietEnabled: true,
            PrefKey.quietStart: 23,
            PrefKey.quietEnd: 7,
        ])
    }

    static var defaults: UserDefaults { .standard }

    static var thresholds: Thresholds {
        var t = Thresholds()
        t.latencyMs = defaults.integer(forKey: PrefKey.latencyThreshold)
        return t
    }

    static var config: UniFiConfig {
        UniFiConfig(
            host: defaults.string(forKey: PrefKey.host) ?? "",
            site: defaults.string(forKey: PrefKey.site) ?? "default",
            apiKey: Keychain.apiKey() ?? ""
        )
    }

    static func isQuietHour(_ date: Date = .now, calendar: Calendar = .current) -> Bool {
        guard defaults.bool(forKey: PrefKey.quietEnabled) else { return false }
        let start = defaults.integer(forKey: PrefKey.quietStart)
        let end = defaults.integer(forKey: PrefKey.quietEnd)
        let hour = calendar.component(.hour, from: date)
        return start <= end ? (start..<end).contains(hour) : (hour >= start || hour < end)
    }
}
