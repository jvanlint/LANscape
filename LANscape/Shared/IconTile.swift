import SwiftUI

/// A tinted square holding an SF Symbol, as used at the start of list rows.
struct IconTile: View {
    let symbol: String
    var tint: Color = .blue
    var size = Tokens.iconTileSize

    var body: some View {
        Image(systemName: symbol)
            .font(.callout.weight(.medium))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(tint.opacity(0.18), in: .rect(cornerRadius: size / 4))
            .accessibilityHidden(true)
    }
}
