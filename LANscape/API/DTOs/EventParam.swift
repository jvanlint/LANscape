import Foundation

nonisolated struct EventParam: Decodable, Sendable, Equatable {
    let id: String?
    let name: String?

    enum CodingKeys: String, CodingKey { case id, name }

    init(id: String?, name: String?) {
        self.id = id
        self.name = name
    }

    init(from decoder: Decoder) throws {
        if let c = try? decoder.container(keyedBy: CodingKeys.self) {
            id = (try? c.decodeIfPresent(FlexibleString.self, forKey: .id))??.value
            name = (try? c.decodeIfPresent(FlexibleString.self, forKey: .name))??.value
        } else {
            let single = try decoder.singleValueContainer()
            name = try? single.decode(FlexibleString.self).value
            id = nil
        }
    }
}
