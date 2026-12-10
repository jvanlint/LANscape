import Foundation
import OSLog
import UserNotifications

/// Turns changes between snapshots into notifications.
///
/// Every alert explains what happened and, where the data allows, why.
/// During quiet hours non-critical alerts are held and delivered as one
/// summary when quiet hours end.
final class Notifier: NSObject, UNUserNotificationCenterDelegate {
    private var latencyStreak = 0
    private var lastLatencyAlert: Date = .distantPast
    private var downStreak = 0
    private var reportedDown = false
    private var lastLossBucket: Double = 0
    private var seenNewClientEvents = Set<String>()
    private var primedNewClients = false
    private var held: [String] = []
    private var wasQuiet = false

    private let center = UNUserNotificationCenter.current()
    private let log = Logger(subsystem: "LANscape", category: "Notifications")
    private var defaults: UserDefaults { Preferences.defaults }

    func requestAuthorization() {
        center.delegate = self
        Task {
            do {
                let granted = try await center.requestAuthorization(options: [.alert, .sound])
                if !granted { log.notice("Notifications were not allowed; alerts will be skipped.") }
            } catch {
                log.error("Notification authorisation failed: \(error.localizedDescription)")
            }
        }
    }

    // MARK: Live changes

    func process(previous: LiveSnapshot?, current: LiveSnapshot, history: HistorySnapshot?) {
        flushIfQuietHoursEnded()
        checkInternet(current)
        checkLatency(current, history: history)
        guard let previous else { return }
        checkDevices(previous: previous, current: current)
        checkFirmware(current)
    }

    func processUnreachable() {
        downStreak += 1
    }

    private func checkInternet(_ current: LiveSnapshot) {
        let enabled = defaults.bool(forKey: PrefKey.notifyInternetDown)
        let isp = current.internet.ispName
        if current.internet.isUp {
            if reportedDown, enabled {
                post(title: String(localized: "Internet is back"), body: String(localized: "\(isp) is reachable again."), critical: true)
            }
            downStreak = 0
            reportedDown = false
            return
        }
        downStreak += 1
        if downStreak == 2, !reportedDown, enabled {
            reportedDown = true
            post(title: String(localized: "Internet is down"),
                 body: String(localized: "\(isp) isn't responding. Your local network is still up."),
                 critical: true)
        }
    }

    /// Fires when latency stays above the threshold for two polls, at most every 30 minutes.
    private func checkLatency(_ current: LiveSnapshot, history: HistorySnapshot?) {
        let threshold = defaults.integer(forKey: PrefKey.latencyThreshold)
        guard let latency = current.internet.latencyMs, latency > threshold else {
            latencyStreak = 0
            return
        }
        latencyStreak += 1
        guard latencyStreak >= 2, Date.now.timeIntervalSince(lastLatencyAlert) > 1800,
              defaults.bool(forKey: PrefKey.notifyLatency) else { return }
        lastLatencyAlert = .now
        post(title: String(localized: "High latency on \(current.internet.ispName)"),
             body: latencyExplanation(latency, live: current, history: history))
    }

    private func checkDevices(previous: LiveSnapshot, current: LiveSnapshot) {
        let before = Dictionary(previous.devices.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        for device in current.devices {
            guard let old = before[device.id] else { continue }

            if defaults.bool(forKey: PrefKey.notifyDeviceOffline) {
                if old.isOnline && !device.isOnline {
                    let body = old.clientCount > 0
                        ? String(localized: "The console can't reach this \(device.model). Its \(old.clientCount) clients will move to other access points if they can.")
                        : String(localized: "The console can't reach this \(device.model).")
                    post(title: String(localized: "\(device.name) is offline"), body: body)
                } else if !old.isOnline && device.isOnline {
                    post(title: String(localized: "\(device.name) is back online"), body: String(localized: "Reconnected to the console."))
                }
            }

            if defaults.bool(forKey: PrefKey.notifyDFS),
               let was = old.radio(.ghz5), let now = device.radio(.ghz5),
               was.channel != now.channel, was.isDFS {
                post(title: String(localized: "\(device.name) left channel \(was.channel)"),
                     body: String(localized: "Its 5 GHz radio moved to channel \(now.channel). Channel \(was.channel) is a radar (DFS) channel, so this is usually radar detection. Clients may have dropped for a few seconds."))
            }
        }
    }

    private func checkFirmware(_ current: LiveSnapshot) {
        guard defaults.bool(forKey: PrefKey.notifyFirmware) else { return }
        var seen = Set(defaults.stringArray(forKey: PrefKey.notifiedFirmware) ?? [])
        for device in current.devices where device.upgradable {
            guard seen.insert("\(device.id)|\(device.version)").inserted else { continue }
            post(title: String(localized: "Update available for \(device.name)"),
                 body: String(localized: "\(device.model) is on \(device.version). Install the update from UniFi Network when convenient."))
        }
        defaults.set(Array(seen), forKey: PrefKey.notifiedFirmware)
    }

    // MARK: History changes

    func process(previousHistory: HistorySnapshot?, history: HistorySnapshot, live: LiveSnapshot?) {
        checkPacketLoss(history, live: live)
        checkNewClients(history)
    }

    private func checkPacketLoss(_ history: HistorySnapshot, live: LiveSnapshot?) {
        let threshold = defaults.double(forKey: PrefKey.lossThreshold)
        guard let latest = history.latencyDay.last, let loss = latest.avgPacketLossPct,
              loss > threshold, latest.timestamp > lastLossBucket,
              defaults.bool(forKey: PrefKey.notifyLoss) else { return }
        lastLossBucket = latest.timestamp
        let percent = (loss / 100).formatted(.percent.precision(.fractionLength(1)))
        let isp = live?.internet.ispName ?? String(localized: "your connection")
        post(title: String(localized: "Packet loss on \(isp)"),
             body: String(localized: "\(percent) of pings were lost in the last 5 minutes."))
    }

    /// The first fetch only primes the list, so existing devices don't all alert at launch.
    private func checkNewClients(_ history: HistorySnapshot) {
        let fresh = history.newClientEvents.filter { !seenNewClientEvents.contains($0.id) }
        seenNewClientEvents.formUnion(fresh.map(\.id))
        defer { primedNewClients = true }
        guard primedNewClients, defaults.bool(forKey: PrefKey.notifyNewClient) else { return }
        for event in fresh {
            let name = event.parameter("CLIENT") ?? String(localized: "A new device")
            let body = event.parameter("WLAN").map { String(localized: "\(name) connected to \($0) for the first time.") }
                ?? String(localized: "\(name) connected for the first time.")
            post(title: String(localized: "New device joined"), body: body)
        }
    }

    // MARK: Helpers

    private func latencyExplanation(_ latency: Int, live: LiveSnapshot, history: HistorySnapshot?) -> String {
        let samples = (history?.latencyDay ?? []).compactMap(\.avgLatencyMs).sorted()
        var text = samples.isEmpty
            ? String(localized: "\(latency) ms to the internet.")
            : String(localized: "\(latency) ms to the internet (normal \(Int(samples[samples.count / 2].rounded())) ms).")
        if let capacity = history?.capacityUpMbps, capacity > 0 {
            let uploadMbps = live.internet.uploadBps / 1_000_000
            text += " " + (uploadMbps / capacity < 0.5
                ? String(localized: "Your network is quiet, so this is likely your ISP.")
                : String(localized: "Your upload is busy (\(Int(uploadMbps.rounded())) Mbps), which can cause this."))
        }
        return text
    }

    private func post(title: String, body: String, critical: Bool = false) {
        if !critical, Preferences.isQuietHour() {
            held.append(title)
            return
        }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = critical ? .default : nil
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        Task {
            do {
                try await center.add(request)
            } catch {
                log.error("Couldn't post notification: \(error.localizedDescription)")
            }
        }
    }

    private func flushIfQuietHoursEnded() {
        let quiet = Preferences.isQuietHour()
        defer { wasQuiet = quiet }
        guard wasQuiet, !quiet, !held.isEmpty else { return }
        let count = held.count
        var body = held.prefix(3).joined(separator: "\n")
        if count > 3 { body += "\n" + String(localized: "…and \(count - 3) more") }
        held.removeAll()
        post(title: String(localized: "Overnight summary · \(count) alerts"), body: body)
    }

    // Show banners even while the popover is open.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    /// Clicking the update notification opens Sparkle's update window.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        guard response.notification.request.identifier == AppUpdater.notificationID else { return }
        await MainActor.run {
            NotificationCenter.default.post(name: AppUpdater.showUpdateNotification, object: nil)
        }
    }
}
