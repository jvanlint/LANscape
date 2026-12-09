import Foundation

nonisolated struct DeviceDTO: Decodable, Sendable {
    let mac: String
    let name: String?
    let model: String?
    let type: String?
    let state: Int?
    let version: String?
    let uptime: Int?
    let upgradable: Bool?
    let ip: String?
    let numSta: Int?
    let uplink: Uplink?
    let radioTable: [Radio]?
    let radioTableStats: [RadioStats]?

    enum CodingKeys: String, CodingKey {
        case mac, name, model, type, state, version, uptime, upgradable, ip, uplink
        case numSta = "num_sta"
        case radioTable = "radio_table"
        case radioTableStats = "radio_table_stats"
    }

    nonisolated struct Uplink: Decodable, Sendable {
        let uplinkMac: String?
        let uplinkRemotePort: Int?
        let speed: Int?
        let type: String?

        enum CodingKeys: String, CodingKey {
            case speed, type
            case uplinkMac = "uplink_mac"
            case uplinkRemotePort = "uplink_remote_port"
        }
    }


    nonisolated struct Radio: Decodable, Sendable {
        let name: String
        let radio: String
        let channel: FlexibleString?
        let ht: FlexibleString?
    }

    nonisolated struct RadioStats: Decodable, Sendable {
        let name: String
        let radio: String?
        let channel: Int?
        let bw: Int?
        let cuTotal: Int?
        let cuSelfRx: Int?
        let cuSelfTx: Int?
        let numSta: Int?
        let txPower: Int?
        let txRetries: Int?
        let txPackets: Int?

        enum CodingKeys: String, CodingKey {
            case name, radio, channel, bw
            case cuTotal = "cu_total"
            case cuSelfRx = "cu_self_rx"
            case cuSelfTx = "cu_self_tx"
            case numSta = "num_sta"
            case txPower = "tx_power"
            case txRetries = "tx_retries"
            case txPackets = "tx_packets"
        }
    }
}
