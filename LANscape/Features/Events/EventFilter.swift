import Foundation

enum EventFilter: CaseIterable, Identifiable {
    case all, internet, devices, wifi, settings
    var id: Self { self }

    var title: String {
        switch self {
        case .all: String(localized: "All")
        case .internet: String(localized: "Internet")
        case .devices: String(localized: "Devices")
        case .wifi: String(localized: "Wi-Fi")
        case .settings: String(localized: "Settings")
        }
    }

    func matches(_ event: NetworkEvent) -> Bool {
        switch self {
        case .all: true
        case .internet: event.kind == .internet
        case .devices: event.kind == .devices
        case .wifi: event.kind == .wifi
        case .settings: event.kind == .settings
        }
    }
}
