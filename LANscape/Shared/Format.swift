import Foundation

/// Display formatting built on `FormatStyle`, so output follows the person's locale.
nonisolated enum Format {
    /// Bits per second → "42 Mbps", "850 kbps", "1.2 Gbps".
    static func bitrate(_ bps: Double) -> String {
        switch bps {
        case ..<1_000_000:
            String(localized: "\((bps / 1_000).formatted(.number.precision(.fractionLength(0)))) kbps")
        case ..<10_000_000:
            String(localized: "\((bps / 1_000_000).formatted(.number.precision(.fractionLength(1)))) Mbps")
        case ..<1_000_000_000:
            String(localized: "\((bps / 1_000_000).formatted(.number.precision(.fractionLength(0)))) Mbps")
        default:
            String(localized: "\((bps / 1_000_000_000).formatted(.number.precision(.fractionLength(2)))) Gbps")
        }
    }

    static func mbps(_ value: Double) -> String {
        bitrate(value * 1_000_000)
    }

    static func milliseconds(_ value: Double, fractionDigits: Int = 0) -> String {
        String(localized: "\(value.formatted(.number.precision(.fractionLength(fractionDigits)))) ms")
    }

    /// A 0–100 percentage → "0.4%".
    static func percent(_ value: Double) -> String {
        (value / 100).formatted(.percent.precision(.fractionLength(1)))
    }

    static func bytes(_ value: Double) -> String {
        Int64(value).formatted(.byteCount(style: .decimal, spellsOutZero: false))
    }

    /// "10 d 16 h", "3 h 12 m", "5 m".
    static func duration(_ interval: TimeInterval) -> String {
        let minutes = Int(interval / 60)
        let days = minutes / 1440, hours = (minutes % 1440) / 60, mins = minutes % 60
        if days > 0 { return String(localized: "\(days) d \(hours) h") }
        if hours > 0 { return String(localized: "\(hours) h \(mins) m") }
        return String(localized: "\(mins) m")
    }

    static func time(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }

    static func relative(_ date: Date, now: Date = .now) -> String {
        let seconds = now.timeIntervalSince(date)
        if seconds < 60 { return String(localized: "now") }
        if seconds < 3600 { return String(localized: "\(Int(seconds / 60)) m ago") }
        if seconds < 86_400 { return String(localized: "\(Int(seconds / 3600)) h ago") }
        return date.formatted(.dateTime.weekday(.abbreviated))
    }

    static func dayHeader(_ date: Date, calendar: Calendar) -> String {
        if calendar.isDateInToday(date) { return String(localized: "Today") }
        if calendar.isDateInYesterday(date) { return String(localized: "Yesterday") }
        return date.formatted(.dateTime.weekday(.wide).day().month(.abbreviated))
    }

    static func dayAndTime(_ date: Date) -> String {
        "\(date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))) · \(time(date))"
    }

    /// "1 · 36 · 85 DFS" — each radio's channel.
    static func channels(_ device: UniFiDevice) -> String {
        device.radios.map { $0.isDFS ? String(localized: "\($0.channel) DFS") : "\($0.channel)" }.joined(separator: " · ")
    }
}
