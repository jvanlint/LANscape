import Foundation

/// A client that needs a look, and why.
nonisolated struct AttentionItem: Sendable, Identifiable, Equatable {
    nonisolated enum Reason: Sendable, Equatable {
        case lowExperience(Int)
        case weakSignal(Int)
        case roaming(perDay: Double)
    }

    let client: NetworkClient
    let reason: Reason
    var id: String { client.id }
}
