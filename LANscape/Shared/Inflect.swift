import Foundation

/// Applies automatic grammar agreement to a localized string, e.g.
/// `inflect("^[\(count) client](inflect: true)")` → "1 client" / "3 clients".
nonisolated func inflect(_ value: String.LocalizationValue) -> String {
    String(AttributedString(localized: value).characters)
}
