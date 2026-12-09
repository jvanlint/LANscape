import Foundation

nonisolated struct InternetStatus: Sendable, Equatable {
    let ispName: String
    let wanIP: String?
    let isUp: Bool
    let latencyMs: Int?
    let uptime: TimeInterval?
    let downloadBps: Double
    let uploadBps: Double
    let speedTestDownMbps: Double?
    let speedTestUpMbps: Double?
    let speedTestDate: Date?
}
