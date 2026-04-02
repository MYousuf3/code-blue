import SwiftUI
import UIKit

enum AppTheme {
    static let background = dynamic(
        light: UIColor(red: 0.94, green: 0.97, blue: 1.0, alpha: 1),
        dark: UIColor(red: 0.08, green: 0.13, blue: 0.19, alpha: 1)
    )
    static let surface = dynamic(
        light: UIColor(red: 0.98, green: 0.99, blue: 1.0, alpha: 1),
        dark: UIColor(red: 0.12, green: 0.18, blue: 0.24, alpha: 1)
    )
    static let card = dynamic(
        light: UIColor.white.withAlphaComponent(0.92),
        dark: UIColor(red: 0.14, green: 0.21, blue: 0.29, alpha: 0.92)
    )
    static let primary = dynamic(
        light: UIColor(red: 0.20, green: 0.45, blue: 0.67, alpha: 1),
        dark: UIColor(red: 0.62, green: 0.80, blue: 0.94, alpha: 1)
    )
    static let secondary = dynamic(
        light: UIColor(red: 0.40, green: 0.62, blue: 0.78, alpha: 1),
        dark: UIColor(red: 0.51, green: 0.70, blue: 0.84, alpha: 1)
    )
    static let accent = dynamic(
        light: UIColor(red: 0.55, green: 0.74, blue: 0.86, alpha: 1),
        dark: UIColor(red: 0.36, green: 0.55, blue: 0.70, alpha: 1)
    )

    static let gradient = LinearGradient(
        colors: [background, surface],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    private static func dynamic(light: UIColor, dark: UIColor) -> Color {
        Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? dark : light
        })
    }
}
