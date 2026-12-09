import Foundation

/// Decodes a JSON string, number or bool into a string. UniFi mixes these freely
/// (e.g. a radio's `channel` is `"auto"` or `36`, CPU load is `"72.1"`).
nonisolated struct FlexibleString: Decodable, Sendable, Hashable {
    let value: String

    init(_ value: String) { self.value = value }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let string = try? container.decode(String.self) {
            value = string
        } else if let int = try? container.decode(Int.self) {
            value = String(int)
        } else if let double = try? container.decode(Double.self) {
            value = String(double)
        } else if let bool = try? container.decode(Bool.self) {
            value = String(bool)
        } else {
            throw DecodingError.typeMismatch(
                String.self,
                .init(codingPath: decoder.codingPath, debugDescription: "Not a scalar")
            )
        }
    }

    var int: Int? { Int(value) ?? Double(value).map { Int($0) } }
    var double: Double? { Double(value) }
}
