import SwiftUI

/// An uppercase section title with an optional link-style action.
struct SectionHeader: View {
    let title: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack {
            Text(title.uppercased())
                .font(Typography.sectionHeader)
                .kerning(0.4)
                .foregroundStyle(.secondary)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(.link)
                    .font(.caption.weight(.medium))
            }
        }
        .padding(.horizontal, 4)
        .padding(.top, 2)
    }
}
