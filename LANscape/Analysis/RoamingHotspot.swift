import Foundation

/// A client that switches access points unusually often.
nonisolated struct RoamingHotspot: Sendable, Identifiable, Equatable {
    let client: NetworkClient
    let perDay: Double
    let stats: RoamingStats
    var id: String { client.id }
}
