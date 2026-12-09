import Foundation

enum ClientFilter: CaseIterable, Identifiable {
    case all, wifi, wired, attention
    var id: Self { self }

    /// `nil` means wired and wireless both match.
    var wired: Bool? {
        switch self {
        case .wifi: false
        case .wired: true
        case .all, .attention: nil
        }
    }

    func title(live: LiveSnapshot, attentionCount: Int) -> String {
        let wifi = live.wirelessClients.count
        return switch self {
        case .all: String(localized: "All \(live.clients.count)")
        case .wifi: String(localized: "Wi-Fi \(wifi)")
        case .wired: String(localized: "Wired \(live.clients.count - wifi)")
        case .attention: String(localized: "Attention \(attentionCount)")
        }
    }
}
