import SwiftUI

/// A client flagged for low experience, frequent roaming or weak signal.
struct AttentionRow: View {
    let item: AttentionItem

    var body: some View {
        let (subtitle, value, detail) = describe(item.reason)
        ListRow(symbol: "laptopcomputer", tint: .orange, title: item.client.name, subtitle: subtitle,
                value: value, valueStatus: .warning, detail: detail, status: .warning)
    }

    private func describe(_ reason: AttentionItem.Reason) -> (String, String, String) {
        switch reason {
        case .lowExperience(let score):
            (item.client.connectionSummary, (Double(score) / 100).formatted(.percent), String(localized: "experience"))
        case .weakSignal(let dbm):
            (item.client.connectionSummary, String(localized: "\(dbm) dBm"), String(localized: "weak signal"))
        case .roaming(let perDay):
            (String(localized: "Switches access points about every \(Int(1440 / max(perDay, 1))) min"),
             "\(Int(perDay.rounded()))×", String(localized: "roams/day"))
        }
    }
}
