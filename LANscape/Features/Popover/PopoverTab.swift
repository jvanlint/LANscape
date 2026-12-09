import SwiftUI

enum PopoverTab: String, CaseIterable, Identifiable {
    case overview, internet, wifi, clients, events

    var id: Self { self }

    var title: String {
        switch self {
        case .overview: String(localized: "Overview")
        case .internet: String(localized: "Internet")
        case .wifi: String(localized: "Wi-Fi")
        case .clients: String(localized: "Clients")
        case .events: String(localized: "Events")
        }
    }

    /// ⌘1 … ⌘5.
    var shortcut: KeyEquivalent {
        KeyEquivalent(Character("\((Self.allCases.firstIndex(of: self) ?? 0) + 1)"))
    }
}
