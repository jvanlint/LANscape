import Foundation

nonisolated struct DashboardDTO: Decodable, Sendable {
    let wanActivity: WanActivity?
    let wan: WanSection?
    let speedTest: SpeedTestSection?

    enum CodingKeys: String, CodingKey {
        case wan
        case wanActivity = "wan_activity"
        case speedTest = "speed_test"
    }

    nonisolated struct WanActivity: Decodable, Sendable {
        let activityByNetworkGroup: [String: Group]?

        enum CodingKeys: String, CodingKey {
            case activityByNetworkGroup = "activity_by_network_group"
        }

        nonisolated struct Group: Decodable, Sendable {
            let history: [ActivityPoint]
        }
    }

    nonisolated struct WanSection: Decodable, Sendable {
        let wanDetails: [WanDetail]?

        enum CodingKeys: String, CodingKey { case wanDetails = "wan_details" }
    }

    nonisolated struct WanDetail: Decodable, Sendable {
        let isp: ISP?
        let networkGroup: String?
        let networkName: String?
        let stats: Stats?

        enum CodingKeys: String, CodingKey {
            case isp, stats
            case networkGroup = "network_group"
            case networkName = "network_name"
        }

        nonisolated struct ISP: Decodable, Sendable {
            let name: String?
            let capabilities: Capabilities?
        }

        nonisolated struct Capabilities: Decodable, Sendable {
            let downloadKbps: Double?
            let uploadKbps: Double?

            enum CodingKeys: String, CodingKey {
                case downloadKbps = "download_kilobits_per_second"
                case uploadKbps = "upload_kilobits_per_second"
            }
        }

        nonisolated struct Stats: Decodable, Sendable {
            let monthlyBytes: Double?
            let serviceLatencies: [ServiceLatency]?

            enum CodingKeys: String, CodingKey {
                case monthlyBytes = "monthly_bytes"
                case serviceLatencies = "service_latencies"
            }
        }

        nonisolated struct ServiceLatency: Decodable, Sendable {
            let latency: Double?
            let serviceName: String

            enum CodingKeys: String, CodingKey {
                case latency
                case serviceName = "service_name"
            }
        }
    }

    nonisolated struct SpeedTestSection: Decodable, Sendable {
        let data: [SpeedTest]?
    }

    nonisolated struct SpeedTest: Decodable, Sendable {
        let downloadMbps: Double?
        let uploadMbps: Double?
        let latencyMs: Double?
        let time: Double?
        let wanNetworkgroup: String?

        enum CodingKeys: String, CodingKey {
            case time
            case downloadMbps = "download_mbps"
            case uploadMbps = "upload_mbps"
            case latencyMs = "latency_ms"
            case wanNetworkgroup = "wan_networkgroup"
        }
    }
}
