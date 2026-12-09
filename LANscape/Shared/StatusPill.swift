import SwiftUI

/// The header's overall-health capsule.
struct StatusPill: View {
    let health: OverallHealth

    var body: some View {
        let status = RowStatus(health.level)
        HStack(spacing: 5) {
            StatusIndicator(status: status)
            Text(health.summary).font(.caption.weight(.medium)).lineLimit(1)
        }
        .foregroundStyle(status.color)
        .padding(.vertical, 3)
        .padding(.leading, 7)
        .padding(.trailing, 8)
        .background(status.color.opacity(0.14), in: .capsule)
        .accessibilityElement(children: .combine)
    }
}
