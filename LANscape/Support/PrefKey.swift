import Foundation

/// UserDefaults keys. Views bind to these with `@AppStorage`; the store reads
/// them when it polls, so the two never disagree.
nonisolated enum PrefKey {
    static let host = "console.host"
    static let site = "console.site"
    static let refreshSeconds = "refresh.seconds"
    static let slowOnBattery = "refresh.slowOnBattery"
    static let menuBarMode = "menuBar.mode"
    static let notifyLatency = "notify.latency"
    static let latencyThreshold = "notify.latency.threshold"
    static let notifyLoss = "notify.loss"
    static let lossThreshold = "notify.loss.threshold"
    static let notifyInternetDown = "notify.internetDown"
    static let notifyDeviceOffline = "notify.deviceOffline"
    static let notifyDFS = "notify.dfs"
    static let notifyFirmware = "notify.firmware"
    static let notifyNewClient = "notify.newClient"
    static let quietEnabled = "quiet.enabled"
    static let quietStart = "quiet.startHour"
    static let quietEnd = "quiet.endHour"
    static let dismissedSuggestions = "wifi.dismissedSuggestions"
    static let notifiedFirmware = "notify.firmware.seen"
}
