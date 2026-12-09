import SwiftUI

/// A rounded group of `ListRow`s.
struct RowGroup<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) { content }
            .padding(2)
            .background(.fill.quaternary, in: .rect(cornerRadius: Tokens.cardRadius))
    }
}
