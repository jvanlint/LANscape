import SwiftUI

/// One 80 MHz block on the 5 GHz map. Highlighted when more than one AP uses it.
struct ChannelColumn: View {
    let label: String
    let accessPoints: [UniFiDevice]
    let colors: [String: Color]

    var body: some View {
        let clash = accessPoints.count > 1
        VStack(spacing: 3) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(accessPoints.isEmpty ? .tertiary : .secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            ForEach(accessPoints) { ap in
                AccessPointChip(name: ap.shortName, color: clash && ap.id != accessPoints.first?.id ? .orange : colors[ap.id] ?? .blue)
            }
        }
        .padding(3)
        .frame(maxWidth: .infinity, minHeight: 62, alignment: .top)
        .background(clash ? AnyShapeStyle(.orange.opacity(0.12)) : AnyShapeStyle(.fill.quinary), in: .rect(cornerRadius: 6))
        .overlay {
            RoundedRectangle(cornerRadius: 6).strokeBorder(clash ? Color.orange.opacity(0.5) : .clear)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText(clash: clash))
    }

    private func accessibilityText(clash: Bool) -> String {
        guard !accessPoints.isEmpty else { return String(localized: "Channels \(label): unused") }
        let names = accessPoints.map(\.name).formatted()
        return clash
            ? String(localized: "Channels \(label): \(names), overlapping")
            : String(localized: "Channels \(label): \(names)")
    }
}
