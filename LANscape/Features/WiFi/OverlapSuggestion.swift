import SwiftUI

/// Explains a channel overlap and the least disruptive fix.
struct OverlapSuggestion: View {
    let overlap: ChannelOverlap
    let accessPoints: [UniFiDevice]
    let onDismiss: (ChannelOverlap) -> Void
    @Environment(NetworkStore.self) private var store
    @Environment(\.openURL) private var openURL

    private var message: String {
        let range = overlap.sharedRange
        let shared = range.contains("–")
            ? String(localized: "Both use channels \(range).")
            : String(localized: "Both use channel \(range).")
        return shared + " " + overlap.suggestion(allAccessPoints: accessPoints)
    }

    var body: some View {
        Callout(
            style: .warning,
            title: String(localized: "\(overlap.first.name) \(overlap.band.label) overlaps \(overlap.second.name)"),
            message: message
        ) {
            HStack(spacing: 8) {
                if store.config.devicesURL != nil {
                    Button("Open in UniFi", action: openDevices)
                        .buttonStyle(.borderedProminent)
                        .tint(.orange)
                }
                Button("Dismiss", action: dismiss)
            }
            .controlSize(.small)
        }
    }

    private func openDevices() {
        if let url = store.config.devicesURL { openURL(url) }
    }

    private func dismiss() {
        onDismiss(overlap)
    }
}
