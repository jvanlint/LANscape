import SwiftUI

/// Shown when the console can't be reached and there's no earlier data.
struct ConnectionErrorView: View {
    @Environment(NetworkStore.self) private var store
    let error: UniFiError

    var body: some View {
        ContentUnavailableView {
            Label("Can't connect", systemImage: "exclamationmark.triangle")
        } description: {
            Text(error.localizedDescription)
        } actions: {
            HStack {
                Button("Try Again", action: store.refreshNow)
                OpenSettingsButton(title: String(localized: "Settings…"))
            }
        }
    }
}

#Preview {
    ConnectionErrorView(error: .unreachable("The request timed out."))
        .frame(width: Tokens.popoverWidth)
        .environment(PreviewData.store)
}
