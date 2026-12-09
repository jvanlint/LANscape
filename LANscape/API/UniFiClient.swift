import Foundation

/// Talks to a UniFi OS console. All calls are read-only.
///
/// Network and JSON decoding run off the main actor (`@concurrent`) so a large
/// event page never stalls the menu bar.
nonisolated final class UniFiClient: Sendable {
    let config: UniFiConfig
    private let base: URL
    private let session: URLSession

    init(config: UniFiConfig) throws(UniFiError) {
        guard config.isComplete, let base = config.baseURL else { throw .notConfigured }
        self.config = config
        self.base = base
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 15
        configuration.waitsForConnectivity = false
        configuration.httpAdditionalHeaders = ["Accept": "application/json"]
        session = URLSession(
            configuration: configuration,
            delegate: ConsoleTrustDelegate(trustedHost: base.host() ?? ""),
            delegateQueue: nil
        )
    }

    deinit { session.finishTasksAndInvalidate() }

    // MARK: Endpoints

    private var legacy: String { "proxy/network/api/s/\(config.site)" }
    private var v2: String { "proxy/network/v2/api/site/\(config.site)" }

    @concurrent func sysInfo() async throws -> SysInfo? {
        let envelope: ListEnvelope<SysInfo> = try await get("\(legacy)/stat/sysinfo")
        return envelope.data.first
    }

    @concurrent func health() async throws -> [HealthSubsystem] {
        let envelope: ListEnvelope<HealthSubsystem> = try await get("\(legacy)/stat/health")
        return envelope.data
    }

    @concurrent func devices() async throws -> [DeviceDTO] {
        let envelope: ListEnvelope<DeviceDTO> = try await get("\(legacy)/stat/device")
        return envelope.data
    }

    @concurrent func clients() async throws -> [ClientDTO] {
        let envelope: ListEnvelope<ClientDTO> = try await get("\(legacy)/stat/sta")
        return envelope.data
    }

    @concurrent func wlans() async throws -> [WLANDTO] {
        let envelope: ListEnvelope<WLANDTO> = try await get("\(legacy)/rest/wlanconf")
        return envelope.data
    }

    @concurrent func networks() async throws -> [NetworkConfDTO] {
        let envelope: ListEnvelope<NetworkConfDTO> = try await get("\(legacy)/rest/networkconf")
        return envelope.data
    }

    /// `historySeconds` of 86 400 gives 5-minute buckets; 604 800 gives hourly ones.
    @concurrent func dashboard(historySeconds: Int) async throws -> DashboardDTO {
        try await get("\(v2)/aggregated-dashboard", query: [URLQueryItem(name: "historySeconds", value: String(historySeconds))])
    }

    /// One page of the system log, filtered server-side by category and/or key.
    @concurrent func events(
        since: Date,
        until: Date = .now,
        categories: [String]? = nil,
        keys: [String]? = nil,
        pageSize: Int = 500,
        page: Int = 0
    ) async throws -> EventPageDTO {
        let query = EventQuery(
            timestampFrom: Int64(since.timeIntervalSince1970 * 1000),
            timestampTo: Int64(until.timeIntervalSince1970 * 1000),
            pageSize: pageSize,
            pageNumber: page,
            categories: categories,
            keys: keys
        )
        return try await post("\(v2)/system-log/all", body: query)
    }

    /// How many events match, without downloading them.
    @concurrent func eventCount(since: Date, keys: [String]) async throws -> Int {
        let page = try await events(since: since, keys: keys, pageSize: 1)
        return page.totalElementCount ?? page.data?.count ?? 0
    }

    // MARK: Transport

    private func get<T: Decodable>(_ path: String, query: [URLQueryItem] = []) async throws -> T {
        var url = base.appending(path: path)
        if !query.isEmpty { url.append(queryItems: query) }
        return try await send(URLRequest(url: url))
    }

    private func post<T: Decodable, Body: Encodable>(_ path: String, body: Body) async throws -> T {
        var request = URLRequest(url: base.appending(path: path))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)
        return try await send(request)
    }

    private func send<T: Decodable>(_ request: URLRequest) async throws -> T {
        var request = request
        request.setValue(config.apiKey, forHTTPHeaderField: "X-API-KEY")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError {
            throw UniFiError.unreachable(error.localizedDescription)
        }

        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        switch status {
        case 200..<300: break
        case 401, 403: throw UniFiError.unauthorized
        default: throw UniFiError.http(status)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw UniFiError.decoding(request.url?.lastPathComponent ?? "response")
        }
    }
}
