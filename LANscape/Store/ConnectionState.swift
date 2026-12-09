import Foundation

/// Where the app stands with the console. Kept separate from the data so views
/// that only route on connection state don't re-render on every poll.
nonisolated enum ConnectionState: Sendable, Equatable {
    case notConfigured
    case connecting
    case connected
    /// The last refresh failed; earlier data may still be on screen.
    case failed(UniFiError)
}
