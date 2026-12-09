import Foundation

/// One bucket of WAN history. 5-minute buckets for a 24 h window, hourly for 7 days.
nonisolated struct ActivityPoint: Decodable, Sendable, Identifiable, Equatable {
    let timestamp: Double
    let avgLatencyMs: Double?
    let maxLatencyMs: Double?
    let avgPacketLossPct: Double?
    let avgRxRateBps: Double?
    let avgTxRateBps: Double?
    let maxRxRateBps: Double?
    let maxTxRateBps: Double?

    var id: Double { timestamp }
    var date: Date { Date(timeIntervalSince1970: timestamp / 1000) }

    enum CodingKeys: String, CodingKey {
        case timestamp
        case avgLatencyMs = "avg_latency_ms"
        case maxLatencyMs = "max_latency_ms"
        case avgPacketLossPct = "avg_packet_loss_pct"
        case avgRxRateBps = "avg_rx_rate_bps"
        case avgTxRateBps = "avg_tx_rate_bps"
        case maxRxRateBps = "max_rx_rate_bps"
        case maxTxRateBps = "max_tx_rate_bps"
    }
}
