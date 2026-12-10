import SwiftUI

/// Footer button shown when a scheduled check found an update the user hasn't seen.
struct UpdateBadge: View {
    let version: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label("Update to \(version)", systemImage: "arrow.down.circle.fill")
                .font(.caption.weight(.medium))
        }
        .buttonStyle(.borderless)
        .foregroundStyle(.tint)
        .help("A new version of LANscape is ready to install")
    }
}

#Preview {
    UpdateBadge(version: "1.1.0") {}
        .padding()
}
