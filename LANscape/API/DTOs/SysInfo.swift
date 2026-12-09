import Foundation

nonisolated struct SysInfo: Decodable, Sendable {
    let version: String?
    let hostname: String?
    let uptime: Int?
}
