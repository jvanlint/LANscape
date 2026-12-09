import Foundation

/// Latency from the gateway to a well-known service, e.g. Cloudflare.
nonisolated struct ServiceLatency: Sendable, Equatable, Identifiable {
    let name: String
    let milliseconds: Double
    var id: String { name }
}
