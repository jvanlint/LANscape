import SwiftUI

/// A small coloured dot, or a symbol when the person has asked not to rely on colour.
struct StatusIndicator: View {
    let status: RowStatus
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor

    var body: some View {
        Group {
            if differentiateWithoutColor {
                Image(systemName: status.symbol)
                    .font(.caption2)
                    .foregroundStyle(status.color)
            } else {
                Circle()
                    .fill(status.color)
                    .frame(width: 6, height: 6)
            }
        }
        .accessibilityHidden(true)
    }
}
