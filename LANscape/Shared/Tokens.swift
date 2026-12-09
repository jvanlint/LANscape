import SwiftUI

/// Shared sizes and type styles, so every screen matches the design file.
enum Tokens {
    static let popoverWidth = 360.0
    static let maxContentHeight = 600.0
    static let contentPadding = 12.0
    static let sectionSpacing = 10.0
    static let cardPadding = 12.0
    static let cardRadius = 10.0
    static let controlRadius = 7.0
    static let iconTileSize = 28.0
    static let gridSpacing = 8.0
}

/// Named type styles. Weights are set here once rather than scattered.
enum Typography {
    static let rowTitle = Font.callout.weight(.medium)
    static let cardTitle = Font.callout.weight(.medium)
    static let figure = Font.title2.weight(.semibold)
    static let metric = Font.title3.weight(.semibold)
    static let rowValue = Font.callout.weight(.semibold)
    static let sectionHeader = Font.caption.weight(.semibold)
    static let chip = Font.caption2.weight(.semibold)
    static let tab = Font.callout.weight(.medium)
}
