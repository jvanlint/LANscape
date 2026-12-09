import Foundation

/// Static sample data shaped like a real home network, for SwiftUI previews only.
enum PreviewData {
    static let store = NetworkStore(preview: live, history: history)

    static let now = Date.now

    static func radio(_ band: Band, _ channel: Int, _ width: Int, util: Int, clients: Int) -> RadioInfo {
        RadioInfo(band: band, channel: channel, width: width, isAutoChannel: false, utilization: util, clients: clients)
    }

    static func device(_ name: String, _ model: String, _ kind: UniFiDevice.Kind, clients: Int = 0, radios: [RadioInfo] = []) -> UniFiDevice {
        UniFiDevice(id: name, name: name, model: model, kind: kind, isOnline: true, version: "8.8.14", upgradable: false,
                    uptime: 1_130_000, clientCount: clients, radios: radios, uplinkMac: nil, uplinkPort: nil)
    }

    static let devices: [UniFiDevice] = [
        device("Dream Machine", "UDM Pro SE", .gateway),
        device("U7-Pro-Wall (Living)", "U7 Pro Wall", .accessPoint, clients: 15,
               radios: [radio(.ghz24, 1, 20, util: 39, clients: 9), radio(.ghz5, 36, 80, util: 7, clients: 6), radio(.ghz6, 85, 160, util: 3, clients: 0)]),
        device("U7-Pro-Wall (Office)", "U7 Pro Wall", .accessPoint, clients: 13,
               radios: [radio(.ghz24, 11, 20, util: 40, clients: 6), radio(.ghz5, 149, 80, util: 7, clients: 7), radio(.ghz6, 117, 160, util: 3, clients: 0)]),
        device("U7-Pro-Wall (Family)", "U7 Pro Wall", .accessPoint, clients: 8,
               radios: [radio(.ghz24, 6, 20, util: 33, clients: 7), radio(.ghz5, 100, 80, util: 5, clients: 1), radio(.ghz6, 21, 160, util: 3, clients: 0)]),
        device("AC Pro", "AC Pro", .accessPoint, clients: 1,
               radios: [radio(.ghz24, 11, 20, util: 34, clients: 1), radio(.ghz5, 36, 80, util: 6, clients: 0)]),
        device("Core Switch", "Pro Max 16 PoE", .switchDevice),
    ]

    static func client(_ name: String, ap: String?, band: Band?, signal: Int?, satisfaction: Int?, gen: String?, rate: Double?, bps: Double, ssid: String? = "HomeNet") -> NetworkClient {
        NetworkClient(id: name, name: name, ip: "192.168.1.\(abs(name.hashValue) % 200 + 20)", isWired: band == nil, ssid: band == nil ? nil : ssid,
                      apMac: ap, apName: ap, band: band, channel: nil, signal: signal, satisfaction: satisfaction,
                      linkRateMbps: rate, wifiGeneration: gen, throughputBps: bps, switchName: band == nil ? "Core Switch" : nil, switchPort: band == nil ? 7 : nil)
    }

    static let clients: [NetworkClient] = [
        client("MacBook Pro", ap: "U7-Pro-Wall (Office)", band: .ghz5, signal: -52, satisfaction: 100, gen: "Wi-Fi 6", rate: 1080, bps: 42_000_000),
        client("Meta Quest 3", ap: "U7-Pro-Wall (Living)", band: .ghz6, signal: -70, satisfaction: 100, gen: "Wi-Fi 6E", rate: 1729, bps: 18_000_000),
        client("Air Purifier", ap: "U7-Pro-Wall (Family)", band: .ghz24, signal: -53, satisfaction: 70, gen: "Wi-Fi 4", rate: 72, bps: 2_000, ssid: "HomeMesh"),
        client("iPhone", ap: "U7-Pro-Wall (Living)", band: .ghz5, signal: -74, satisfaction: 100, gen: "Wi-Fi 6", rate: 480, bps: 400_000),
        client("Mac", ap: "U7-Pro-Wall (Family)", band: .ghz5, signal: -76, satisfaction: 99, gen: "Wi-Fi 6", rate: 288, bps: 100_000),
        client("Nest Hub Kitchen", ap: "U7-Pro-Wall (Family)", band: .ghz24, signal: -39, satisfaction: 99, gen: "Wi-Fi 4", rate: 72, bps: 900_000, ssid: "HomeIoT"),
        client("Macmini", ap: nil, band: nil, signal: nil, satisfaction: nil, gen: nil, rate: 1000, bps: 3_000_000),
    ]

    static let live = LiveSnapshot(
        gateway: GatewayInfo(name: "Dream Machine", model: "UDM Pro SE", networkVersion: "11.1.61"),
        internet: InternetStatus(ispName: "Example ISP", wanIP: "203.0.113.10", isUp: true, latencyMs: 9, uptime: 941_000,
                                 downloadBps: 4_200_000, uploadBps: 600_000, speedTestDownMbps: 518, speedTestUpMbps: 53,
                                 speedTestDate: now.addingTimeInterval(-2 * 86_400)),
        devices: devices,
        clients: clients
    )

    static func series(hours: Int, step: TimeInterval, spikes: [Int: Double]) -> [ActivityPoint] {
        let count = Int(Double(hours) * 3600 / step)
        return (0..<count).map { i in
            let base = 9 + sin(Double(i) / 5) * 1.2
            let peak = spikes[i]
            return ActivityPoint(timestamp: (now.timeIntervalSince1970 - Double(count - i) * step) * 1000,
                                 avgLatencyMs: peak.map { $0 * 0.4 } ?? base, maxLatencyMs: peak ?? base + 3,
                                 avgPacketLossPct: 0, avgRxRateBps: 300_000, avgTxRateBps: 80_000,
                                 maxRxRateBps: 40_000_000, maxTxRateBps: 6_000_000)
        }
    }

    static func event(_ key: String, _ category: String, _ severity: String, title: String, message: String, hoursAgo: Double, params: [String: String] = [:]) -> NetworkEvent {
        NetworkEvent(id: UUID().uuidString, key: key, category: category, subcategory: nil, severity: severity, title: title, message: message,
                     date: now.addingTimeInterval(-hoursAgo * 3600),
                     parameters: params.mapValues { EventParam(id: nil, name: $0) })
    }

    static let history = HistorySnapshot(
        latencyDay: series(hours: 24, step: 300, spikes: [40: 33]),
        latencyWeek: series(hours: 168, step: 3600, spikes: [35: 37, 131: 31]),
        serviceLatencies: [ServiceLatency(name: "cloudflare", milliseconds: 10), ServiceLatency(name: "microsoft", milliseconds: 19), ServiceLatency(name: "google", milliseconds: 12)],
        monthlyBytes: 934_000_000_000,
        capacityDownMbps: 518,
        capacityUpMbps: 46,
        notableEvents: [
            event("AP_CHANGED_CHANNELS", "UNIFI_DEVICES", "LOW", title: "AP Channel Change", message: "U7-Pro-Wall (Family) moved to channel 100 from 44.", hoursAgo: 1),
            event("MADE_CHANGES_MULTIPLE_SETTING_OBJECTS", "AUDIT", "MEDIUM", title: "Settings Changed", message: "UniFi User made 2 changes to Device settings.", hoursAgo: 1.1),
            event("DEVICE_UNREACHABLE", "UNIFI_DEVICES", "HIGH", title: "Device Offline", message: "U7-Pro-Wall (Office) went offline.", hoursAgo: 28),
            event("ISP_HIGH_LATENCY_2", "INTERNET_AND_WAN", "MEDIUM", title: "High Latency", message: "Internet connection WAN1 Example ISP is experiencing high latency.", hoursAgo: 42, params: ["LATENCY": "31"]),
            event("ISP_HIGH_LATENCY_2", "INTERNET_AND_WAN", "MEDIUM", title: "High Latency", message: "Internet connection WAN1 Example ISP is experiencing high latency.", hoursAgo: 128, params: ["LATENCY": "37"]),
            event("ISP_HIGH_LATENCY_2", "INTERNET_AND_WAN", "MEDIUM", title: "High Latency", message: "Internet connection WAN1 Example ISP is experiencing high latency.", hoursAgo: 280, params: ["LATENCY": "39"]),
            event("ISP_HIGH_LATENCY_2", "INTERNET_AND_WAN", "MEDIUM", title: "High Latency", message: "Internet connection WAN1 Example ISP is experiencing high latency.", hoursAgo: 315, params: ["LATENCY": "101"]),
        ],
        newClientEvents: [],
        roaming: ["iPhone": RoamingStats(count: 273, mostCommonPair: ("U7-Pro-Wall (Family)", "U7-Pro-Wall (Living)"), typicalSignal: -74)],
        threatCount: 1_350,
        roamCount: 590,
        wifiDropCount: 87,
        wlans: [
            WLANDTO(id: "1", name: "HomeNet", enabled: true, wlanBands: ["2g", "5g", "6g"], wlanBand: nil, wpaMode: "wpa2", wpa3Support: true, hideSSID: false, networkconfID: "lan"),
            WLANDTO(id: "2", name: "HomeIoT", enabled: true, wlanBands: ["2g"], wlanBand: nil, wpaMode: "wpa2", wpa3Support: true, hideSSID: false, networkconfID: "iot"),
            WLANDTO(id: "3", name: "HomeMesh", enabled: true, wlanBands: ["2g"], wlanBand: nil, wpaMode: "wpa2", wpa3Support: true, hideSSID: true, networkconfID: "lan"),
            WLANDTO(id: "4", name: "Guest", enabled: true, wlanBands: ["2g", "5g", "6g"], wlanBand: nil, wpaMode: "wpa2", wpa3Support: true, hideSSID: false, networkconfID: "lan"),
        ],
        networks: [
            NetworkConfDTO(id: "lan", name: "Default", purpose: "corporate", vlan: nil),
            NetworkConfDTO(id: "iot", name: "IoT", purpose: "corporate", vlan: FlexibleString("20")),
        ]
    )
}
