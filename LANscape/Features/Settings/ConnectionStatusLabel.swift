import SwiftUI

/// The coloured status line under the connection fields.
struct ConnectionStatusLabel: View {
    @Environment(NetworkStore.self) private var store
    let testState: ConnectionTestState
    let saveError: String?

    var body: some View {
        if let saveError {
            StatusLine(text: saveError, status: .critical)
        } else {
            switch testState {
            case .idle:
                switch store.connection {
                case .connected:
                    StatusLine(text: String(localized: "Connected · \(store.live?.gateway.model ?? store.config.host)"), status: .ok)
                case .failed(let error):
                    StatusLine(text: error.localizedDescription, status: .critical)
                case .connecting, .notConfigured:
                    EmptyView()
                }
            case .testing:
                ProgressView().controlSize(.small)
            case .success(let detail):
                StatusLine(text: String(localized: "Connected · \(detail)"), status: .ok)
            case .failure(let message):
                StatusLine(text: message, status: .critical)
            }
        }
    }
}

private struct StatusLine: View {
    let text: String
    let status: RowStatus

    var body: some View {
        HStack(spacing: 6) {
            StatusIndicator(status: status)
            Text(text).font(.callout).foregroundStyle(.secondary).lineLimit(2)
        }
    }
}
