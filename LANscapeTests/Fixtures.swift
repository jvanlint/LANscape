import Foundation
@testable import LANscape

/// Small builders so each test states only what it cares about.
enum Fixtures {
    static func radio(_ band: Band, _ channel: Int, width: Int = 80, clients: Int = 1) -> RadioInfo {
        RadioInfo(band: band, channel: channel, width: band == .ghz24 ? 20 : width, isAutoChannel: false, utilization: 10, clients: clients)
    }

    static func accessPoint(_ name: String, online: Bool = true, radios: [RadioInfo]) -> UniFiDevice {
        UniFiDevice(id: name, name: name, model: "U7 Pro Wall", kind: .accessPoint, isOnline: online, version: "8.8.14",
                    upgradable: false, uptime: 1000, clientCount: radios.reduce(0) { $0 + $1.clients },
                    radios: radios, uplinkMac: nil, uplinkPort: nil)
    }

    static func client(
        _ name: String,
        wired: Bool = false,
        signal: Int? = -55,
        satisfaction: Int? = 100,
        ssid: String? = "Home",
        throughput: Double = 0
    ) -> NetworkClient {
        NetworkClient(id: name, name: name, ip: "192.168.1.10", isWired: wired, ssid: wired ? nil : ssid,
                      apMac: nil, apName: wired ? nil : "U7-Pro-Wall (Living)", band: wired ? nil : .ghz5, channel: nil,
                      signal: wired ? nil : signal, satisfaction: satisfaction, linkRateMbps: 866,
                      wifiGeneration: wired ? nil : "Wi-Fi 6", throughputBps: throughput, switchName: nil, switchPort: nil)
    }

    static func live(
        internetUp: Bool = true,
        latency: Int = 9,
        devices: [UniFiDevice] = [],
        clients: [NetworkClient] = []
    ) -> LiveSnapshot {
        LiveSnapshot(
            gateway: GatewayInfo(name: "Gateway", model: "UDM Pro SE", networkVersion: "11.1.61"),
            internet: InternetStatus(ispName: "ISP", wanIP: nil, isUp: internetUp, latencyMs: latency, uptime: 100,
                                     downloadBps: 0, uploadBps: 0, speedTestDownMbps: nil, speedTestUpMbps: nil, speedTestDate: nil),
            devices: devices,
            clients: clients
        )
    }

    static func event(key: String, hour: Int, calendar: Calendar) -> NetworkEvent {
        let date = calendar.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: hour))!
        return NetworkEvent(id: UUID().uuidString, key: key, category: "INTERNET_AND_WAN", subcategory: nil,
                            severity: "MEDIUM", title: "", message: "", date: date, parameters: [:])
    }

    static func history(roaming: [String: RoamingStats] = [:], wlans: [WLANDTO] = [], networks: [NetworkConfDTO] = []) -> HistorySnapshot {
        HistorySnapshot(latencyDay: [], latencyWeek: [], serviceLatencies: [], monthlyBytes: nil, capacityDownMbps: nil,
                        capacityUpMbps: nil, notableEvents: [], newClientEvents: [], roaming: roaming, threatCount: 0,
                        roamCount: 0, wifiDropCount: 0, wlans: wlans, networks: networks)
    }

    static func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try JSONDecoder().decode(T.self, from: Data(json.utf8))
    }
}
