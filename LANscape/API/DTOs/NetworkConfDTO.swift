import Foundation

nonisolated struct NetworkConfDTO: Decodable, Sendable, Equatable {
    let id: String
    let name: String?
    let purpose: String?
    let vlan: FlexibleString?

    enum CodingKeys: String, CodingKey {
        case name, purpose, vlan
        case id = "_id"
    }
}
