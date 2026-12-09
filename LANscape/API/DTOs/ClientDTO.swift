import Foundation

nonisolated struct ClientDTO: Decodable, Sendable {
    let mac: String
    let hostname: String?
    let name: String?
    let oui: String?
    let ip: String?
    let isWired: Bool?
    let essid: String?
    let apMac: String?
    let radio: String?
    let channel: Int?
    let signal: Int?
    let satisfaction: Int?
    let txRate: Int?
    let radioProto: String?
    let txBytesRate: Double?
    let rxBytesRate: Double?
    let uptime: Int?
    let swMac: String?
    let swPort: Int?

    enum CodingKeys: String, CodingKey {
        case mac, hostname, name, oui, ip, essid, radio, channel, signal, satisfaction, uptime
        case isWired = "is_wired"
        case apMac = "ap_mac"
        case txRate = "tx_rate"
        case radioProto = "radio_proto"
        case txBytesRate = "tx_bytes-r"
        case rxBytesRate = "rx_bytes-r"
        case swMac = "sw_mac"
        case swPort = "sw_port"
    }
}
