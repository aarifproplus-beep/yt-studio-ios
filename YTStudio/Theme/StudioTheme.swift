import SwiftUI

extension Color {
    init(argb: UInt64) {
        let a = Double((argb >> 24) & 0xFF) / 255.0
        let r = Double((argb >> 16) & 0xFF) / 255.0
        let g = Double((argb >> 8) & 0xFF) / 255.0
        let b = Double(argb & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a == 0 && argb <= 0xFFFFFF ? 1.0 : a)
    }

    init(hex: UInt64, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

struct StudioTheme {
    // Dark theme colors (exact match from Android Color.kt)
    static let darkBg = Color(hex: 0x0F0F0F)
    static let darkCard = Color(hex: 0x181818)
    static let darkCardElevated = Color(hex: 0x242424)
    static let darkSurfaceVariant = Color(hex: 0x2A2A2A)
    static let darkBorder = Color(hex: 0x2E2E2E)
    static let darkTextPrimary = Color(hex: 0xF1F1F1)
    static let darkTextSecondary = Color(hex: 0xAAAAAA)
    static let darkTextMuted = Color(hex: 0x717171)

    // Light theme colors (exact match from Android Color.kt)
    static let lightBg = Color(hex: 0xFFFFFF)
    static let lightCard = Color(hex: 0xFFFFFF)
    static let lightSurfaceVariant = Color(hex: 0xF2F2F2)
    static let lightBorder = Color(hex: 0xE8E8E8)
    static let lightTextPrimary = Color(hex: 0x0F0F0F)
    static let lightTextSecondary = Color(hex: 0x606060)
    static let lightTextMuted = Color(hex: 0x909090)

    // Status Badges & Analytics Indicators
    static let statusGreen = Color(hex: 0x107C41)
    static let statusSlate = Color(hex: 0x505A60)
    static let statusGrey = Color(hex: 0x757575)

    // Brand & Metric Accents
    static let red = Color(hex: 0xFF0000)
    static let redLight = Color(hex: 0xFF4E4E)
    static let redDark = Color(hex: 0xCC0000)

    static let green = Color(hex: 0x2BA640)
    static let greenLight = Color(hex: 0x26D07C)
    static let greenBg = Color(hex: 0xE8F5E9)
    static let greenText = Color(hex: 0x1B5E20)

    static let blue = Color(hex: 0x065FD4)
    static let blueLight = Color(hex: 0x3EA6FF)
    static let blueBg = Color(hex: 0xE3F2FD)
    static let purple = Color(hex: 0x7B1FA2)
    static let purpleLight = Color(hex: 0xB388FF)
    static let amber = Color(hex: 0xF57F17)
    static let orange = Color(hex: 0xE65100)
    static let devRed = Color(hex: 0xEF5350)
    static let devGrey = Color(hex: 0x9E9E9E)

    let isDark: Bool

    var background: Color { isDark ? Self.darkBg : Self.lightBg }
    var surface: Color { isDark ? Self.darkCard : Self.lightCard }
    var card: Color { isDark ? Self.darkCard : Self.lightCard }
    var cardElevated: Color { isDark ? Self.darkCardElevated : Self.lightSurfaceVariant }
    var surfaceVariant: Color { isDark ? Self.darkSurfaceVariant : Self.lightSurfaceVariant }
    var border: Color { isDark ? Self.darkBorder : Self.lightBorder }
    var divider: Color { isDark ? Color(hex: 0x2E2E2E) : Color(hex: 0xEEEEEE) }
    var textPrimary: Color { isDark ? Self.darkTextPrimary : Self.lightTextPrimary }
    var textSecondary: Color { isDark ? Self.darkTextSecondary : Self.lightTextSecondary }
    var textMuted: Color { isDark ? Self.darkTextMuted : Self.lightTextMuted }
    var accentBlue: Color { isDark ? Self.blueLight : Self.blue }
    var accentGreen: Color { isDark ? Self.greenLight : Self.green }
    var primaryContainer: Color { isDark ? Color(hex: 0x2E0000) : Color(hex: 0xFFEBEE) }
    var blueContainer: Color { isDark ? Color(hex: 0x10283E) : Color(hex: 0xE3F2FD) }
    var greenContainer: Color { isDark ? Color(hex: 0x132D1B) : Color(hex: 0xE8F5E9) }
}
