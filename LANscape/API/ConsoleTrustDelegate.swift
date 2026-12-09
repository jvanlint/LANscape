import Foundation

/// UniFi consoles ship with a self-signed certificate. Accept it for the one
/// host the user configured, and use default handling for everything else.
nonisolated final class ConsoleTrustDelegate: NSObject, URLSessionDelegate, Sendable {
    let trustedHost: String

    init(trustedHost: String) { self.trustedHost = trustedHost }

    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge
    ) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        let space = challenge.protectionSpace
        guard space.authenticationMethod == NSURLAuthenticationMethodServerTrust,
              space.host.caseInsensitiveCompare(trustedHost) == .orderedSame,
              let trust = space.serverTrust
        else { return (.performDefaultHandling, nil) }
        return (.useCredential, URLCredential(trust: trust))
    }
}
