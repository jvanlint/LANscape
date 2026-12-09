import Foundation
import Observation

/// Owns the connection to the console and everything the UI shows.
///
/// Polls on two clocks: live state (health, devices, clients) every refresh
/// interval, and history (charts, events, Wi-Fi config) every five minutes.
/// Insights are derived once per refresh, not in view bodies.
///
/// Every published property is `Equatable`, so assigning an unchanged value
/// doesn't notify observers.
@Observable
final class NetworkStore {
    private(set) var connection = ConnectionState.connecting
    private(set) var live: LiveSnapshot?
    private(set) var history: HistorySnapshot?
    private(set) var insights = NetworkInsights()
    private(set) var isRefreshing = false
    private(set) var lastSuccess: Date?
    /// The interval the poller is currently using (longer on battery).
    private(set) var refreshInterval: TimeInterval = 30
    private(set) var config: UniFiConfig

    @ObservationIgnored private var client: UniFiClient?
    @ObservationIgnored private var pollTask: Task<Void, Never>?
    @ObservationIgnored private var lastHistoryFetch: Date = .distantPast
    @ObservationIgnored private let notifier: Notifier?

    private static let historyInterval: TimeInterval = 300

    init() {
        Preferences.register()
        config = Preferences.config
        notifier = Notifier()
        notifier?.requestAuthorization()
        reconnect()
    }

    /// Static data for SwiftUI previews and tests; never polls or notifies.
    init(preview live: LiveSnapshot?, history: HistorySnapshot?, configured: Bool = true) {
        config = UniFiConfig(host: "192.168.1.1", site: "default", apiKey: configured ? "preview" : "")
        notifier = nil
        self.live = live
        self.history = history
        connection = configured ? (live == nil ? .connecting : .connected) : .notConfigured
        lastSuccess = live == nil ? nil : .now
        if let live { insights = NetworkInsights(live: live, history: history, thresholds: Thresholds()) }
    }

    isolated deinit {
        pollTask?.cancel()
    }

    var isConfigured: Bool { connection != .notConfigured }

    /// The status for the menu bar icon and header.
    var health: OverallHealth {
        if case .failed = connection, live == nil { return .unreachable }
        return live == nil ? .connecting : insights.health
    }

    /// The error to show alongside data that may be stale.
    var error: UniFiError? {
        if case .failed(let error) = connection { error } else { nil }
    }

    /// Re-reads the address, site and key, then restarts polling.
    func reconnect() {
        pollTask?.cancel()
        config = Preferences.config
        live = nil
        history = nil
        insights = NetworkInsights()
        lastHistoryFetch = .distantPast
        do {
            client = try UniFiClient(config: config)
            connection = .connecting
        } catch {
            client = nil
            connection = .notConfigured
            return
        }
        pollTask = Task { [weak self] in
            await self?.poll()
        }
    }

    func refreshNow() {
        lastHistoryFetch = .distantPast
        Task { await refresh() }
    }

    /// Checks a candidate configuration without changing the running one.
    static func test(_ config: UniFiConfig) async -> Result<String, UniFiError> {
        do {
            let client = try UniFiClient(config: config)
            async let info = client.sysInfo()
            async let devices = client.devices()
            let gateway = try await devices.first { ["udm", "ugw", "uxg"].contains($0.type ?? "") }
            let version = try await info?.version
            let model = Mapper.modelName(gateway?.model)
            return .success(version.map { String(localized: "\(model) · Network \($0)") } ?? model)
        } catch let error as UniFiError {
            return .failure(error)
        } catch {
            return .failure(.unreachable(error.localizedDescription))
        }
    }

    // MARK: Polling

    /// The menu bar shows live latency, so this polls on a fixed cadence rather
    /// than via `NSBackgroundActivityScheduler`. The sleep tolerance lets the
    /// system coalesce wake-ups, and the interval stretches on battery and in
    /// Low Power Mode.
    private func poll() async {
        while !Task.isCancelled {
            await refresh()
            refreshInterval = Self.currentInterval()
            try? await Task.sleep(for: .seconds(refreshInterval), tolerance: .seconds(refreshInterval * 0.2))
        }
    }

    private static func currentInterval() -> TimeInterval {
        let base = TimeInterval(max(10, Preferences.defaults.integer(forKey: PrefKey.refreshSeconds)))
        let conserve = ProcessInfo.processInfo.isLowPowerModeEnabled
            || (Preferences.defaults.bool(forKey: PrefKey.slowOnBattery) && PowerSource.isOnBattery)
        return conserve ? base * 4 : base
    }

    private func refresh() async {
        guard let client, !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        do {
            async let sys = client.sysInfo()
            async let health = client.health()
            async let devices = client.devices()
            async let clients = client.clients()
            let snapshot = try await Mapper.live(sysInfo: sys, health: health, devices: devices, clients: clients)
            let previous = live
            live = snapshot
            connection = .connected
            lastSuccess = .now
            updateInsights()
            notifier?.process(previous: previous, current: snapshot, history: history)
        } catch {
            connection = .failed(error as? UniFiError ?? .unreachable(error.localizedDescription))
            notifier?.processUnreachable()
            return
        }

        guard Date.now.timeIntervalSince(lastHistoryFetch) >= Self.historyInterval else { return }
        lastHistoryFetch = .now
        let previous = history
        if let fresh = await HistoryLoader.load(client: client, previous: previous) {
            history = fresh
            updateInsights()
            notifier?.process(previousHistory: previous, history: fresh, live: live)
        }
    }

    private func updateInsights() {
        guard let live else { return }
        insights = NetworkInsights(live: live, history: history, thresholds: Preferences.thresholds)
    }
}
