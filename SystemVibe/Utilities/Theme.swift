import SwiftUI

/// Theme constants for the app
struct Theme {
    // Background colors
    static let background = Color(hex: "1C1C1E")
    static let cardBackground = Color(hex: "2C2C2E")
    static let cardBackgroundHover = Color(hex: "3C3C3E")
    
    // Text colors
    static let textPrimary = Color.white
    static let textSecondary = Color(hex: "8E8E93")
    
    // Accent colors
    static let accent = Color(hex: "0A84FF")
    static let accentGradientStart = Color(hex: "0A84FF")
    static let accentGradientEnd = Color(hex: "5AC8FA")
    
    // Status colors
    static let success = Color(hex: "30D158")
    static let warning = Color(hex: "FFD60A")
    static let danger = Color(hex: "FF453A")
    
    // Chart colors
    static let cpuColor = Color(hex: "0A84FF")
    static let memoryColor = Color(hex: "BF5AF2")
    static let uploadColor = Color(hex: "30D158")
    static let downloadColor = Color(hex: "FF9500")
    static let batteryColor = Color(hex: "30D158")
    
    // Dimensions
    static let cornerRadius: CGFloat = 8
    static let cardPadding: CGFloat = 8
    static let popoverWidth: CGFloat = 320
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
