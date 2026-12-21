import SwiftUI

enum Palette {
    static let background = Color(red: 13.0 / 255.0, green: 13.0 / 255.0, blue: 13.0 / 255.0)
    static let accent = Color(red: 158.0 / 255.0, green: 140.0 / 255.0, blue: 255.0 / 255.0)
    static let white = Color.white

    /// Blends white -> accent, matching the "injected" pulse.
    static func pulse(_ phase: Double) -> Color {
        let t = min(max(phase, 0.0), 1.0)
        let red = 1.0 + (158.0 / 255.0 - 1.0) * t
        let green = 1.0 + (140.0 / 255.0 - 1.0) * t
        let blue = 1.0 + (255.0 / 255.0 - 1.0) * t
        return Color(red: red, green: green, blue: blue)
    }
}

enum Metrics {
    static let contentHeight: CGFloat = 300
    static let labelY: CGFloat = 16
    static let labelSize: CGFloat = 15
    static let spriteCenterY: CGFloat = 128
    static let spriteHeight: CGFloat = 116
    static let buttonWidth: CGFloat = 200
    static let buttonHeight: CGFloat = 56
    static let buttonCenterY: CGFloat = 226
    static let cornerRadius: CGFloat = 5
    static let borderWidth: CGFloat = 2
    static let injectSize: CGFloat = 28
}

extension Font {
    static func rubik(_ size: CGFloat) -> Font {
        .custom("Rubik-Regular", size: size)
    }

    static func rubikSemiBold(_ size: CGFloat) -> Font {
        .custom("Rubik-SemiBold", size: size)
    }
}
