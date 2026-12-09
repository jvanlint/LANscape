import Foundation

nonisolated struct RadioInfo: Sendable, Hashable {
    let band: Band
    let channel: Int
    let width: Int
    let isAutoChannel: Bool
    let utilization: Int?
    let clients: Int

    var isDFS: Bool { band == .ghz5 && (52...144).contains(channel) }
    /// Every 20 MHz channel number this radio transmits on.
    var occupiedChannels: [Int] { ChannelPlan.occupied(band: band, channel: channel, width: width) }
}
