import Foundation

nonisolated struct GatewayInfo: Sendable, Equatable {
    let name: String
    let model: String
    let networkVersion: String?
}
