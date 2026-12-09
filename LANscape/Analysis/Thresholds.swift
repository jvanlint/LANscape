import Foundation

/// Limits beyond which the app flags something for attention.
nonisolated struct Thresholds: Sendable, Equatable {
    var latencyMs = 30
    var weakSignalDbm = -75
    var lowSatisfaction = 80
    var roamsPerDay = 20.0
}
