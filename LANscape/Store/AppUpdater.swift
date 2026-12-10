import AppKit
import Observation
import OSLog
import Sparkle
import UserNotifications

/// Sparkle 2 auto-updates, adapted for a menu bar app.
///
/// LANscape has no Dock icon, so an update window opened in the background
/// could go unseen. Scheduled checks therefore use Sparkle's gentle reminders:
/// a found update shows as a badge in the popover footer and a notification,
/// and Sparkle's window appears only when the user acts on either.
@Observable
final class AppUpdater: NSObject, SPUUpdaterDelegate, SPUStandardUserDriverDelegate {
    /// False while a check or install is already running.
    private(set) var canCheckForUpdates = false
    /// The version of an update found by a scheduled check that the user hasn't looked at yet.
    private(set) var pendingVersion: String?

    @ObservationIgnored private var controller: SPUStandardUpdaterController?
    @ObservationIgnored private var canCheckObservation: NSKeyValueObservation?
    @ObservationIgnored private var notificationTask: Task<Void, Never>?
    private let log = Logger(subsystem: "LANscape", category: "Updates")

    nonisolated static let notificationID = "LANscape.update"
    nonisolated static let showUpdateNotification = Notification.Name("LANscape.showUpdate")

    override init() {
        super.init()
        let controller = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: self, userDriverDelegate: self)
        self.controller = controller

        canCheckObservation = controller.updater.observe(\.canCheckForUpdates, options: [.initial, .new]) { [weak self] updater, _ in
            MainActor.assumeIsolated { self?.canCheckForUpdates = updater.canCheckForUpdates }
        }
        notificationTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: Self.showUpdateNotification) {
                self?.checkForUpdates()
            }
        }
    }

    /// For SwiftUI previews: never starts Sparkle or touches the network.
    init(preview pendingVersion: String?) {
        self.pendingVersion = pendingVersion
        canCheckForUpdates = true
        super.init()
    }

    isolated deinit {
        notificationTask?.cancel()
    }

    /// Shows Sparkle's window, bringing a pending update into focus if there is one.
    func checkForUpdates() {
        NSApplication.shared.activate()
        controller?.checkForUpdates(nil)
    }

    var automaticallyChecksForUpdates: Bool {
        get {
            access(keyPath: \.automaticallyChecksForUpdates)
            return controller?.updater.automaticallyChecksForUpdates ?? true
        }
        set {
            withMutation(keyPath: \.automaticallyChecksForUpdates) {
                controller?.updater.automaticallyChecksForUpdates = newValue
            }
        }
    }

    var automaticallyDownloadsUpdates: Bool {
        get {
            access(keyPath: \.automaticallyDownloadsUpdates)
            return controller?.updater.automaticallyDownloadsUpdates ?? false
        }
        set {
            withMutation(keyPath: \.automaticallyDownloadsUpdates) {
                controller?.updater.automaticallyDownloadsUpdates = newValue
            }
        }
    }

    var lastCheck: Date? { controller?.updater.lastUpdateCheckDate }

    /// "1.1.0 (42)" from the running bundle.
    var currentVersion: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(short) (\(build))"
    }

    // MARK: Gentle reminders

    var supportsGentleScheduledUpdateReminders: Bool { true }

    /// Let Sparkle show its window straight away only if the app is already frontmost.
    func standardUserDriverShouldHandleShowingScheduledUpdate(_ update: SUAppcastItem, andInImmediateFocus immediateFocus: Bool) -> Bool {
        immediateFocus
    }

    func standardUserDriverWillHandleShowingUpdate(_ handleShowingUpdate: Bool, forUpdate update: SUAppcastItem, state: SPUUserUpdateState) {
        guard !state.userInitiated else { return }
        pendingVersion = update.displayVersionString
        if !handleShowingUpdate { postNotification(version: update.displayVersionString) }
    }

    func standardUserDriverDidReceiveUserAttention(forUpdate update: SUAppcastItem) {
        clearReminder()
    }

    func standardUserDriverWillFinishUpdateSession() {
        clearReminder()
    }

    private func clearReminder() {
        pendingVersion = nil
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [Self.notificationID])
    }

    private func postNotification(version: String) {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "LANscape \(version) is available")
        content.body = String(localized: "Click to see what's new and install the update.")
        let request = UNNotificationRequest(identifier: Self.notificationID, content: content, trigger: nil)
        Task { [log] in
            do {
                try await UNUserNotificationCenter.current().add(request)
            } catch {
                log.error("Couldn't post update notification: \(error.localizedDescription)")
            }
        }
    }
}
