import SwiftUI

/// Status shown next to a row title or detail. Each case has a colour and a
/// symbol, so status is never conveyed by colour alone.
enum RowStatus: Equatable {
    case ok, warning, critical, inactive

    init(_ level: HealthLevel) {
        self = switch level {
        case .ok: .ok
        case .warning: .warning
        case .critical: .critical
        }
    }

    var color: Color {
        switch self {
        case .ok: .green
        case .warning: .orange
        case .critical: .red
        case .inactive: .gray
        }
    }

    var symbol: String {
        switch self {
        case .ok: "checkmark.circle.fill"
        case .warning: "exclamationmark.triangle.fill"
        case .critical: "xmark.octagon.fill"
        case .inactive: "minus.circle.fill"
        }
    }
}
