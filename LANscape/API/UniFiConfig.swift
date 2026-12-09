import Foundation

nonisolated struct UniFiConfig: Sendable, Equatable {
    var host: String
    var site: String
    var apiKey: String

    /// `https://<host>` whether the user typed a bare IP, a hostname or a full URL.
    var baseURL: URL? {
        let trimmed = host.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let withScheme = trimmed.contains("://") ? trimmed : "https://\(trimmed)"
        guard var components = URLComponents(string: withScheme) else { return nil }
        components.path = ""
        return components.url
    }

    var isComplete: Bool { baseURL != nil && !apiKey.isEmpty && !site.isEmpty }

    /// The UniFi web UI, for "Open UniFi" links.
    var webURL: URL? { baseURL?.appending(path: "network/\(site)/dashboard") }
    var devicesURL: URL? { baseURL?.appending(path: "network/\(site)/devices") }
}
