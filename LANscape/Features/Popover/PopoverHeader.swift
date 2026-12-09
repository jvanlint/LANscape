import SwiftUI

/// Console name, model and the overall-health pill.
struct PopoverHeader: View {
    @Environment(NetworkStore.self) private var store

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "server.rack")
                .font(.callout.bold())
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(.blue.gradient, in: .rect(cornerRadius: 8))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(store.live?.gateway.name ?? "LANscape").font(.headline)
                Text(subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer(minLength: 4)
            if store.isConfigured {
                StatusPill(health: store.health)
            }
        }
        .padding(.top, 14)
        .padding(.bottom, 10)
        .padding(.horizontal, 14)
    }

    private var subtitle: String {
        guard let gateway = store.live?.gateway else {
            return store.isConfigured ? store.config.host : String(localized: "UniFi status")
        }
        guard let version = gateway.networkVersion else { return gateway.model }
        return String(localized: "\(gateway.model) · Network \(version)")
    }
}
