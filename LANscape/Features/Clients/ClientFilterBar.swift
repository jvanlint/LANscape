import SwiftUI

/// All / Wi-Fi / Wired / Attention, with counts.
struct ClientFilterBar: View {
    @Binding var selection: ClientFilter
    let live: LiveSnapshot
    let attentionCount: Int

    var body: some View {
        HStack(spacing: 2) {
            ForEach(ClientFilter.allCases) { filter in
                let highlight = filter == .attention && attentionCount > 0
                Button {
                    selection = filter
                } label: {
                    Text(filter.title(live: live, attentionCount: attentionCount))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(highlight ? AnyShapeStyle(.orange) : (selection == filter ? AnyShapeStyle(.primary) : AnyShapeStyle(.secondary)))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                        .background(selection == filter ? AnyShapeStyle(.fill.secondary) : AnyShapeStyle(.clear), in: .rect(cornerRadius: 5))
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == filter ? .isSelected : [])
            }
        }
        .padding(2)
        .background(.fill.quaternary, in: .rect(cornerRadius: Tokens.controlRadius))
    }
}
