import Foundation

/// Fast-changing state, refreshed every poll.
///
/// Derived lists are computed once here rather than on every view update.
nonisolated struct LiveSnapshot: Sendable, Equatable {
    let gateway: GatewayInfo
    let internet: InternetStatus
    let devices: [UniFiDevice]
    let clients: [NetworkClient]
    let accessPoints: [UniFiDevice]
    let wirelessClients: [NetworkClient]
    let offlineDevices: [UniFiDevice]

    init(gateway: GatewayInfo, internet: InternetStatus, devices: [UniFiDevice], clients: [NetworkClient]) {
        self.gateway = gateway
        self.internet = internet
        self.devices = devices
        self.clients = clients
        accessPoints = devices.filter(\.isAccessPoint).sorted()
        wirelessClients = clients.filter { !$0.isWired }
        offlineDevices = devices.filter { !$0.isOnline }
    }
}
