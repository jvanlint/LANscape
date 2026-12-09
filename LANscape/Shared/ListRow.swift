import SwiftUI

/// Icon, title, subtitle and a trailing value: the row used throughout the popover.
struct ListRow: View {
    let symbol: String
    var tint: Color = .blue
    let title: String
    var subtitle: String?
    var subtitleStatus: RowStatus?
    var value: String?
    var valueStatus: RowStatus?
    var detail: String?
    var status: RowStatus?

    var body: some View {
        HStack(spacing: 10) {
            IconTile(symbol: symbol, tint: tint)
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    if let status { StatusIndicator(status: status) }
                    Text(title).font(Typography.rowTitle).lineLimit(1)
                }
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(subtitleStatus?.color ?? .secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 1) {
                if let value {
                    Text(value)
                        .font(Typography.rowValue)
                        .monospacedDigit()
                        .foregroundStyle(valueStatus?.color ?? .primary)
                }
                if let detail {
                    Text(detail).font(.caption).foregroundStyle(.secondary)
                }
            }
            .fixedSize()
        }
        .padding(.vertical, 7)
        .padding(.leading, 8)
        .padding(.trailing, 10)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
