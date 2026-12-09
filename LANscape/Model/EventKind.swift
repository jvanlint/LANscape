import Foundation

nonisolated enum EventKind: String, Sendable, CaseIterable {
    case internet, devices, wifi, security, settings, other
}
