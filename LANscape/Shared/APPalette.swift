import SwiftUI

/// Distinct, stable colours for access points on the channel map.
enum APPalette {
    static let colors: [Color] = [.blue, .purple, .green, .teal, .pink, .indigo, .mint, .brown]
    static func color(for index: Int) -> Color { colors[index % colors.count] }
}
