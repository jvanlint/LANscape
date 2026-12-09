import SwiftUI

/// The menu bar item: a console glyph whose dot shows overall health, plus
/// latency or throughput depending on Settings → Menu Bar.
struct StatusItemLabel: View {
    let store: NetworkStore
    @AppStorage(PrefKey.menuBarMode) private var mode = MenuBarMode.latency

    var body: some View {
        let health = store.health
        HStack(spacing: 4) {
            Image(nsImage: StatusGlyph.image(for: store.isConfigured ? health.level : nil))
            if let text = text(health: health) {
                Text(text).monospacedDigit()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("LANscape")
        .accessibilityValue(health.summary)
    }

    private func text(health: OverallHealth) -> String? {
        guard store.isConfigured else { return nil }
        if health == .internetDown { return String(localized: "Offline") }
        if health == .unreachable { return String(localized: "No console") }
        guard let internet = store.live?.internet else { return nil }
        return switch mode {
        case .iconOnly: nil
        case .latency: internet.latencyMs.map { String(localized: "\($0) ms") }
        case .throughput: String(localized: "↓ \(Format.bitrate(internet.downloadBps)) ↑ \(Format.bitrate(internet.uploadBps))")
        }
    }
}

#Preview {
    StatusItemLabel(store: PreviewData.store)
        .padding()
}
