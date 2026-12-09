import Foundation

nonisolated enum HealthLevel: Sendable, Comparable {
    case ok, warning, critical
}
