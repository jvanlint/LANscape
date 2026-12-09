import SwiftUI

/// First-run instructions for creating an API key.
struct OnboardingView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Connect to your UniFi console").font(.headline)
            VStack(alignment: .leading, spacing: 6) {
                Label("In UniFi Network, open Settings → Control Plane → Integrations.", systemImage: "1.circle")
                Label("Create an API key and copy it. It's only shown once.", systemImage: "2.circle")
                Label("Paste it into LANscape's Settings with your console's address.", systemImage: "3.circle")
            }
            .font(.callout)
            .foregroundStyle(.secondary)
            OpenSettingsButton()
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(4)
    }
}

#Preview {
    OnboardingView()
        .padding()
        .frame(width: Tokens.popoverWidth)
}
