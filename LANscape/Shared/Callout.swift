import SwiftUI

/// A tinted box for tips and suggested fixes, with optional action buttons.
struct Callout<Actions: View>: View {
    enum Style { case info, warning }

    let style: Style
    var title: String?
    let message: String
    @ViewBuilder let actions: Actions

    private var tint: Color { style == .info ? .blue : .orange }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: style == .info ? "info.circle" : "exclamationmark.triangle")
                .foregroundStyle(tint)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                if let title {
                    Text(title).font(.callout.bold()).foregroundStyle(tint)
                }
                Text(message)
                    .font(.caption)
                    .fixedSize(horizontal: false, vertical: true)
                actions
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Tokens.cardPadding)
        .padding(.vertical, 10)
        .background(tint.opacity(0.1), in: .rect(cornerRadius: Tokens.cardRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Tokens.cardRadius).strokeBorder(tint.opacity(0.3))
        }
    }
}

extension Callout where Actions == EmptyView {
    init(style: Style, title: String? = nil, message: String) {
        self.init(style: style, title: title, message: message) { EmptyView() }
    }
}
