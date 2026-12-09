import Foundation

nonisolated struct ListEnvelope<Item: Decodable & Sendable>: Decodable, Sendable {
    let data: [Item]
}
