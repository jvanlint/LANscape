import SwiftUI

/// Draws the console glyph at display time so its outline follows the menu
/// bar's light or dark appearance, while the status dot keeps its colour.
enum StatusGlyph {
    private static var cache: [String: NSImage] = [:]

    static func image(for level: HealthLevel?) -> NSImage {
        let key = level.map { "\($0)" } ?? "none"
        if let cached = cache[key] { return cached }

        let dot: NSColor? = switch level {
        case .ok: .systemGreen
        case .warning: .systemOrange
        case .critical: .systemRed
        case nil: nil
        }

        let image = NSImage(size: NSSize(width: 19, height: 16), flipped: true) { _ in
            let body = NSBezierPath(roundedRect: NSRect(x: 1.5, y: 3.5, width: 14, height: 9), xRadius: 2.5, yRadius: 2.5)
            body.lineWidth = 1.5
            NSColor.labelColor.setStroke()
            body.stroke()
            NSColor.labelColor.setFill()
            NSBezierPath(roundedRect: NSRect(x: 4.5, y: 7.25, width: 5, height: 1.5), xRadius: 0.75, yRadius: 0.75).fill()

            if let dot {
                // Punch a gap around the dot so it reads cleanly on any wallpaper.
                NSGraphicsContext.current?.compositingOperation = .clear
                NSBezierPath(ovalIn: NSRect(x: 11, y: 8.5, width: 8, height: 8)).fill()
                NSGraphicsContext.current?.compositingOperation = .sourceOver
                dot.setFill()
                NSBezierPath(ovalIn: NSRect(x: 12.25, y: 9.75, width: 5.5, height: 5.5)).fill()
            }
            return true
        }
        image.isTemplate = false
        image.accessibilityDescription = "LANscape"
        cache[key] = image
        return image
    }
}
