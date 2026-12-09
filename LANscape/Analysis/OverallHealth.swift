import Foundation

/// The single status shown on the menu bar icon and in the popover header.
nonisolated struct OverallHealth: Sendable, Equatable {
    let level: HealthLevel
    let summary: String

    static let connecting = OverallHealth(level: .ok, summary: String(localized: "Connecting…"))
    static let unreachable = OverallHealth(level: .critical, summary: String(localized: "Console unreachable"))
    static let internetDown = OverallHealth(level: .critical, summary: String(localized: "Internet down"))
}
