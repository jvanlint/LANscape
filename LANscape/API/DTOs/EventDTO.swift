import Foundation

nonisolated struct EventDTO: Decodable, Sendable {
    let id: String
    let key: String
    let category: String?
    let subcategory: String?
    let severity: String?
    let titleRaw: String?
    let messageRaw: String?
    let timestamp: Double
    let parameters: [String: EventParam]?

    enum CodingKeys: String, CodingKey {
        case id, key, category, subcategory, severity, timestamp, parameters
        case titleRaw = "title_raw"
        case messageRaw = "message_raw"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        key = try c.decode(String.self, forKey: .key)
        category = try c.decodeIfPresent(String.self, forKey: .category)
        subcategory = try c.decodeIfPresent(String.self, forKey: .subcategory)
        severity = try c.decodeIfPresent(String.self, forKey: .severity)
        titleRaw = try c.decodeIfPresent(String.self, forKey: .titleRaw)
        messageRaw = try c.decodeIfPresent(String.self, forKey: .messageRaw)
        timestamp = try c.decode(Double.self, forKey: .timestamp)
        // A malformed parameter must not drop the whole event.
        parameters = try? c.decodeIfPresent([String: EventParam].self, forKey: .parameters)
    }
}
