import SwiftUI

/// Latency from the gateway to Cloudflare, Microsoft, Google and so on.
struct ServiceLatencyStrip: View {
    let services: [ServiceLatency]
    @AppStorage(PrefKey.latencyThreshold) private var threshold = 30

    var body: some View {
        if !services.isEmpty {
            HStack(spacing: 6) {
                ForEach(services) { service in
                    HStack(spacing: 4) {
                        Text(service.name.capitalized).foregroundStyle(.secondary)
                        Text(Format.milliseconds(service.milliseconds))
                            .monospacedDigit()
                            .foregroundStyle(service.milliseconds > Double(threshold) ? .orange : .primary)
                    }
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .frame(maxWidth: .infinity)
                    .background(.fill.quaternary, in: .rect(cornerRadius: Tokens.controlRadius))
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Latency to common services")
        }
    }
}
