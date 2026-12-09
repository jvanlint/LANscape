import Foundation

/// Turns raw controller responses into the app's domain models.
nonisolated enum Mapper {
    static let modelNames: [String: String] = [
        "UDMPROSE": "UDM Pro SE", "UDMPRO": "UDM Pro", "UDM": "Dream Machine", "UDR": "Dream Router",
        "UCGMAX": "Cloud Gateway Max", "UCGULTRA": "Cloud Gateway Ultra", "UDMA6A8": "Dream Machine",
        "U7PIW": "U7 Pro Wall", "U7PG2": "AC Pro", "USPM16P": "Pro Max 16 PoE",
        "USWED35": "Flex 2.5G 5", "USMINI": "Flex Mini",
    ]

    static func modelName(_ code: String?) -> String {
        guard let code else { return "UniFi device" }
        return modelNames[code] ?? code
    }

    static func live(
        sysInfo: SysInfo?,
        health: [HealthSubsystem],
        devices rawDevices: [DeviceDTO],
        clients rawClients: [ClientDTO]
    ) -> LiveSnapshot {
        let devices = rawDevices.map(device)
        let names = Dictionary(devices.map { ($0.id, $0.name) }, uniquingKeysWith: { a, _ in a })

        let wan = health.first { $0.subsystem == "wan" }
        let www = health.first { $0.subsystem == "www" }
        let gatewayDevice = devices.first { $0.kind == .gateway }

        let internet = InternetStatus(
            ispName: wan?.ispName ?? "Internet",
            wanIP: wan?.wanIP,
            isUp: (wan?.status ?? "ok") == "ok" && (www?.status ?? "ok") == "ok",
            latencyMs: www?.latency,
            uptime: www?.uptime.map(TimeInterval.init),
            downloadBps: (wan?.rxBytesRate ?? 0) * 8,
            uploadBps: (wan?.txBytesRate ?? 0) * 8,
            speedTestDownMbps: www?.xputDown,
            speedTestUpMbps: www?.xputUp,
            speedTestDate: www?.speedtestLastrun.map { Date(timeIntervalSince1970: $0) }
        )

        let gateway = GatewayInfo(
            name: gatewayDevice?.name ?? wan?.gwName ?? sysInfo?.hostname ?? "UniFi",
            model: gatewayDevice?.model ?? "UniFi console",
            networkVersion: sysInfo?.version
        )

        let clients = rawClients.map { client($0, deviceNames: names) }
        return LiveSnapshot(gateway: gateway, internet: internet, devices: devices, clients: clients)
    }

    static func device(_ d: DeviceDTO) -> UniFiDevice {
        let kind: UniFiDevice.Kind = switch d.type {
        case "udm", "ugw", "uxg": .gateway
        case "uap": .accessPoint
        case "usw": .switchDevice
        default: .other
        }
        let stats = Dictionary((d.radioTableStats ?? []).map { ($0.name, $0) }, uniquingKeysWith: { a, _ in a })
        let radios: [RadioInfo] = (d.radioTable ?? []).compactMap { r in
            guard let band = Band(rawValue: r.radio) else { return nil }
            let s = stats[r.name]
            guard let channel = s?.channel ?? r.channel?.int else { return nil }
            return RadioInfo(
                band: band,
                channel: channel,
                width: s?.bw ?? r.ht?.int ?? 20,
                isAutoChannel: r.channel?.value == "auto",
                utilization: s?.cuTotal,
                clients: s?.numSta ?? 0
            )
        }.sorted { $0.band < $1.band }

        return UniFiDevice(
            id: d.mac,
            name: d.name ?? modelName(d.model),
            model: modelName(d.model),
            kind: kind,
            isOnline: d.state == 1,
            version: d.version ?? "",
            upgradable: d.upgradable ?? false,
            uptime: TimeInterval(d.uptime ?? 0),
            clientCount: d.numSta ?? radios.reduce(0) { $0 + $1.clients },
            radios: radios,
            uplinkMac: d.uplink?.uplinkMac,
            uplinkPort: d.uplink?.uplinkRemotePort
        )
    }

    static func client(_ c: ClientDTO, deviceNames: [String: String]) -> NetworkClient {
        let wired = c.isWired ?? false
        let band = c.radio.flatMap(Band.init(rawValue:))
        let name = [c.name, c.hostname].compactMap { $0 }.first { !$0.isEmpty }
            ?? c.oui.map { "\($0) \(c.mac.suffix(5))" }
            ?? c.mac
        return NetworkClient(
            id: c.mac,
            name: name,
            ip: c.ip,
            isWired: wired,
            ssid: wired ? nil : c.essid,
            apMac: c.apMac,
            apName: c.apMac.flatMap { deviceNames[$0] },
            band: wired ? nil : band,
            channel: wired ? nil : c.channel,
            signal: wired ? nil : c.signal,
            satisfaction: c.satisfaction.flatMap { $0 >= 0 ? $0 : nil },
            linkRateMbps: c.txRate.map { Double($0) / 1000 },
            wifiGeneration: wired ? nil : generation(proto: c.radioProto, band: band),
            throughputBps: ((c.txBytesRate ?? 0) + (c.rxBytesRate ?? 0)) * 8,
            switchName: c.swMac.flatMap { deviceNames[$0] },
            switchPort: c.swPort
        )
    }

    static func generation(proto: String?, band: Band?) -> String? {
        switch proto {
        case "be": "Wi-Fi 7"
        case "ax": band == .ghz6 ? "Wi-Fi 6E" : "Wi-Fi 6"
        case "ac": "Wi-Fi 5"
        case "ng", "na", "n": "Wi-Fi 4"
        case "a", "b", "g": "Legacy"
        default: nil
        }
    }

    static func event(_ e: EventDTO) -> NetworkEvent {
        let params = e.parameters ?? [:]
        return NetworkEvent(
            id: e.id,
            key: e.key,
            category: e.category ?? "",
            subcategory: e.subcategory,
            severity: e.severity ?? "LOW",
            title: render(e.titleRaw, params) ?? humanise(e.key),
            message: render(e.messageRaw, params) ?? "",
            date: Date(timeIntervalSince1970: e.timestamp / 1000),
            parameters: params
        )
    }

    /// Fills `{PLACEHOLDER}` tokens with parameter names, the way the UniFi UI does.
    static func render(_ template: String?, _ params: [String: EventParam]) -> String? {
        guard var text = template, !text.isEmpty else { return nil }
        for (key, value) in params {
            text = text.replacing("{\(key)}", with: value.name ?? value.id ?? "")
        }
        // Drop any token we had no value for.
        while let open = text.range(of: "{"), let close = text.range(of: "}", range: open.upperBound..<text.endIndex) {
            text.removeSubrange(open.lowerBound..<close.upperBound)
        }
        return text.replacing("  ", with: " ").trimmingCharacters(in: .whitespaces)
    }

    static func humanise(_ key: String) -> String {
        key.replacing("_V2", with: "")
            .replacing("_V3", with: "")
            .replacing("_2", with: "")
            .split(separator: "_").map { $0.capitalized }.joined(separator: " ")
    }
}
