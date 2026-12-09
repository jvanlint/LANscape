import SwiftUI

/// A small coloured label naming an access point on the channel map.
struct AccessPointChip: View {
    let name: String
    let color: Color

    var body: some View {
        Text(name)
            .font(Typography.chip)
            .foregroundStyle(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.vertical, 3)
            .padding(.horizontal, 2)
            .frame(maxWidth: .infinity)
            .background(color.opacity(0.9), in: .rect(cornerRadius: 4))
    }
}
