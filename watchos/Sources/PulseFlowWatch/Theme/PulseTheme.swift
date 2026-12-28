import SwiftUI

enum PulseTheme {
    static let background = Color.black
    static let surface = Color(red: 0.08, green: 0.09, blue: 0.12)
    static let surfaceVariant = Color(red: 0.12, green: 0.15, blue: 0.19)
    static let steps = Color(red: 0.18, green: 0.83, blue: 0.75)       // #2DD4BF
    static let calories = Color(red: 0.98, green: 0.57, blue: 0.24)    // #FB923C
    static let hydration = Color(red: 0.22, green: 0.74, blue: 0.97)   // #38BDF8
    static let heartRate = Color(red: 0.98, green: 0.44, blue: 0.52)   // #FB7185
    static let breath = Color(red: 0.65, green: 0.55, blue: 0.98)      // #A78BFA
    static let textPrimary = Color(red: 0.97, green: 0.98, blue: 0.99)
    static let textMuted = Color(red: 0.58, green: 0.64, blue: 0.72)
}

extension View {
    /// Applies true-black OLED background when Battery Saver mode is enabled,
    /// otherwise uses the watchOS 10+ tinted gradient.
    @ViewBuilder
    func pulseContainerBackground(tint: Color, oledTrueBlack: Bool, opacity: Double = 0.18) -> some View {
        if oledTrueBlack {
            self.containerBackground(Color.black, for: .navigation)
        } else {
            self.containerBackground(tint.opacity(opacity).gradient, for: .navigation)
        }
    }
}
