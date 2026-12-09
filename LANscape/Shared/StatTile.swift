import SwiftUI

/// A label, a large figure and a short detail line.
struct StatTile: View {
    let label: String
    let value: String
    var detail: String?
    var detailStyle: RowStatus?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            Text(value)
                .font(Typography.figure)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            if let detail {
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(detailStyle?.color ?? .secondary)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, Tokens.cardPadding)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.fill.quaternary, in: .rect(cornerRadius: Tokens.cardRadius))
        .accessibilityElement(children: .combine)
    }
}
