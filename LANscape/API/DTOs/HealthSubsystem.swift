import Foundation

nonisolated struct HealthSubsystem: Decodable, Sendable {
    let subsystem: String
    let status: String?
    let numAdopted: Int?
    let numDisconnected: Int?
    let numPending: Int?
    let numUser: Int?
    let wanIP: String?
    let ispName: String?
    let gwVersion: String?
    let gwName: String?
    let latency: Int?
    let uptime: Int?
    let drops: Int?
    let xputUp: Double?
    let xputDown: Double?
    let speedtestLastrun: Double?
    let rxBytesRate: Double?
    let txBytesRate: Double?

    enum CodingKeys: String, CodingKey {
        case subsystem, status, latency, uptime, drops
        case numAdopted = "num_adopted"
        case numDisconnected = "num_disconnected"
        case numPending = "num_pending"
        case numUser = "num_user"
        case wanIP = "wan_ip"
        case ispName = "isp_name"
        case gwVersion = "gw_version"
        case gwName = "gw_name"
        case xputUp = "xput_up"
        case xputDown = "xput_down"
        case speedtestLastrun = "speedtest_lastrun"
        case rxBytesRate = "rx_bytes-r"
        case txBytesRate = "tx_bytes-r"
    }
}
