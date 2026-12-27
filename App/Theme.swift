import SwiftUI

/// Clean dark iOS look. Solid colours only — no gradients.
enum Theme {
    static let background = Color(red: 0.043, green: 0.051, blue: 0.063) // #0B0D10
    static let card = Color(red: 0.082, green: 0.094, blue: 0.114)       // #15181D
    static let cardBorder = Color.white.opacity(0.08)
    static let accent = Color(red: 0.180, green: 0.663, blue: 0.827)     // calm blue
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.62)
    static let warning = Color(red: 0.96, green: 0.72, blue: 0.25)
    static let danger = Color(red: 0.95, green: 0.40, blue: 0.38)
    static let success = Color(red: 0.35, green: 0.82, blue: 0.55)
}

extension View {
    func cardStyle() -> some View {
        self
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Theme.cardBorder, lineWidth: 1)
            )
    }
}
