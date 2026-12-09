import Foundation

nonisolated enum UniFiError: LocalizedError, Equatable {
    case notConfigured
    case unauthorized
    case http(Int)
    case unreachable(String)
    case decoding(String)

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            String(localized: "Add your console's address and API key in Settings.")
        case .unauthorized:
            String(localized: "The console rejected the API key. Create a new one in UniFi Network → Settings → Control Plane → Integrations.")
        case .http(let code):
            String(localized: "The console returned HTTP \(code).")
        case .unreachable(let reason):
            String(localized: "Can't reach the console: \(reason)")
        case .decoding(let what):
            String(localized: "Unexpected response from the console (\(what)).")
        }
    }
}
