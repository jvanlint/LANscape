import SwiftUI

/// Filters clients by name, IP, MAC, access point or SSID.
struct ClientSearchField: View {
    @Binding var text: String
    let total: Int

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            TextField("Search \(total) clients by name, IP or MAC", text: $text)
                .textFieldStyle(.plain)
            if !text.isEmpty {
                Button("Clear Search", systemImage: "xmark.circle.fill", action: clear)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
            }
        }
        .font(.callout)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.fill.tertiary, in: .rect(cornerRadius: Tokens.controlRadius))
    }

    private func clear() {
        text = ""
    }
}
