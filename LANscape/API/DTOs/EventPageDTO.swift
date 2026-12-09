import Foundation

nonisolated struct EventPageDTO: Decodable, Sendable {
    let data: [EventDTO]?
    let totalElementCount: Int?
    let totalPageCount: Int?

    enum CodingKeys: String, CodingKey {
        case data
        case totalElementCount = "total_element_count"
        case totalPageCount = "total_page_count"
    }
}
