import SwiftUI

enum Theme {
    enum Colors {
        static let background = Color(red: 14/255, green: 15/255, blue: 18/255)
        static let surface = Color(red: 24/255, green: 26/255, blue: 30/255)
        static let paper = Color(red: 246/255, green: 247/255, blue: 251/255)
        static let accentPrimary = Color(red: 1.0, green: 59/255, blue: 48/255)
        static let accentSecondary = Color(red: 110/255, green: 231/255, blue: 247/255)
        static let accentTertiary = Color(red: 167/255, green: 139/255, blue: 250/255)
        static let gradientHighlight = LinearGradient(colors: [accentSecondary, accentTertiary], startPoint: .topLeading, endPoint: .bottomTrailing)
        static let divider = Color.white.opacity(0.1)
        static let success = Color.green
        static let warning = Color.orange
        static let danger = Color.red
    }

    enum Typography {
        static func largeTitle() -> Font { .system(.largeTitle, design: .rounded).bold() }
        static func title2() -> Font { .system(.title2, design: .rounded).weight(.semibold) }
        static func body() -> Font { .system(.body, design: .rounded) }
        static func caption() -> Font { .system(.caption2, design: .rounded).weight(.medium) }
    }

    enum Metrics {
        static let cornerRadius: CGFloat = 24
        static let padding: CGFloat = 20
        static let elevation: CGFloat = 8
        static let minTapSize: CGFloat = 48
    }
}
