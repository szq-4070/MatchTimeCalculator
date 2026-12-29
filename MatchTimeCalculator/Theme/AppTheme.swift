import Foundation
import SwiftUI

struct ThemePalette {
    var background: Color
    var card: Color
    var cardSecondary: Color
    var separator: Color
    var label: Color
    var secondaryLabel: Color
    var accent: Color
    var accentSecondary: Color
    var success: Color
    var warning: Color
    var danger: Color
    var isDark: Bool

    init(
        background: Color,
        card: Color,
        cardSecondary: Color,
        separator: Color,
        label: Color,
        secondaryLabel: Color,
        accent: Color,
        accentSecondary: Color,
        success: Color,
        warning: Color,
        danger: Color,
        isDark: Bool
    ) {
        self.background = background
        self.card = card
        self.cardSecondary = cardSecondary
        self.separator = separator
        self.label = label
        self.secondaryLabel = secondaryLabel
        self.accent = accent
        self.accentSecondary = accentSecondary
        self.success = success
        self.warning = warning
        self.danger = danger
        self.isDark = isDark
    }

    static let systemLight = ThemePalette(
        background: Color(.systemGroupedBackground),
        card: Color(.secondarySystemGroupedBackground),
        cardSecondary: Color(.tertiarySystemGroupedBackground),
        separator: Color(.separator),
        label: Color(.label),
        secondaryLabel: Color(.secondaryLabel),
        accent: Color(red: 0.00, green: 0.48, blue: 1.00),
        accentSecondary: Color(red: 0.35, green: 0.34, blue: 0.95),
        success: Color(red: 0.12, green: 0.75, blue: 0.35),
        warning: Color(red: 1.00, green: 0.62, blue: 0.05),
        danger: Color(red: 1.00, green: 0.27, blue: 0.23),
        isDark: false
    )

    static let systemDark = ThemePalette(
        background: Color(.systemGroupedBackground),
        card: Color(.secondarySystemGroupedBackground),
        cardSecondary: Color(.tertiarySystemGroupedBackground),
        separator: Color(.separator),
        label: Color(.label),
        secondaryLabel: Color(.secondaryLabel),
        accent: Color(red: 0.29, green: 0.63, blue: 1.00),
        accentSecondary: Color(red: 0.42, green: 0.45, blue: 1.00),
        success: Color(red: 0.20, green: 0.82, blue: 0.42),
        warning: Color(red: 1.00, green: 0.70, blue: 0.20),
        danger: Color(red: 1.00, green: 0.41, blue: 0.38),
        isDark: true
    )
}

struct AppTheme: Identifiable, Equatable {
    var id: String
    var name: String
    var light: ThemePalette
    var dark: ThemePalette

    var tint: Color { light.accent }

    static let system = AppTheme(
        id: "system",
        name: "系统",
        light: .systemLight,
        dark: .systemDark
    )

    static let graphite = AppTheme(
        id: "graphite",
        name: "石墨",
        light: ThemePalette(
            background: Color(hex: "#F4F5F7"), card: Color(hex: "#FFFFFF"), cardSecondary: Color(hex: "#E9ECEF"),
            separator: Color(hex: "#D7DBE0"), label: Color(hex: "#16181D"), secondaryLabel: Color(hex: "#69707D"),
            accent: Color(hex: "#3B82F6"), accentSecondary: Color(hex: "#64748B"), success: Color(hex: "#16A34A"),
            warning: Color(hex: "#F59E0B"), danger: Color(hex: "#DC2626"), isDark: false
        ),
        dark: ThemePalette(
            background: Color(hex: "#0B0D10"), card: Color(hex: "#151920"), cardSecondary: Color(hex: "#202634"),
            separator: Color(hex: "#303947"), label: Color(hex: "#F4F6F8"), secondaryLabel: Color(hex: "#98A2B3"),
            accent: Color(hex: "#60A5FA"), accentSecondary: Color(hex: "#94A3B8"), success: Color(hex: "#4ADE80"),
            warning: Color(hex: "#FBBF24"), danger: Color(hex: "#F87171"), isDark: true
        )
    )

    static let ocean = AppTheme(
        id: "ocean",
        name: "深海",
        light: ThemePalette(
            background: Color(hex: "#EEF7FB"), card: Color(hex: "#FFFFFF"), cardSecondary: Color(hex: "#DDEFF7"),
            separator: Color(hex: "#C4E0EB"), label: Color(hex: "#073042"), secondaryLabel: Color(hex: "#4C7486"),
            accent: Color(hex: "#0077B6"), accentSecondary: Color(hex: "#00B4D8"), success: Color(hex: "#0CA678"),
            warning: Color(hex: "#F08C00"), danger: Color(hex: "#E03131"), isDark: false
        ),
        dark: ThemePalette(
            background: Color(hex: "#041923"), card: Color(hex: "#0B2A3A"), cardSecondary: Color(hex: "#12384D"),
            separator: Color(hex: "#1E4A61"), label: Color(hex: "#E8F7FC"), secondaryLabel: Color(hex: "#84ACBC"),
            accent: Color(hex: "#33B5E5"), accentSecondary: Color(hex: "#3DDC97"), success: Color(hex: "#3DDC97"),
            warning: Color(hex: "#FFB020"), danger: Color(hex: "#FF6B6B"), isDark: true
        )
    )

    static let forest = AppTheme(
        id: "forest",
        name: "森林",
        light: ThemePalette(
            background: Color(hex: "#F1F8F3"), card: Color(hex: "#FFFFFF"), cardSecondary: Color(hex: "#E1F0E7"),
            separator: Color(hex: "#C8E0D1"), label: Color(hex: "#123524"), secondaryLabel: Color(hex: "#587B69"),
            accent: Color(hex: "#1F8A4C"), accentSecondary: Color(hex: "#64A30D"), success: Color(hex: "#16A34A"),
            warning: Color(hex: "#D97706"), danger: Color(hex: "#DC2626"), isDark: false
        ),
        dark: ThemePalette(
            background: Color(hex: "#07140D"), card: Color(hex: "#10261A"), cardSecondary: Color(hex: "#183726"),
            separator: Color(hex: "#254B35"), label: Color(hex: "#EAF7EF"), secondaryLabel: Color(hex: "#8CAF9B"),
            accent: Color(hex: "#34D399"), accentSecondary: Color(hex: "#A3E635"), success: Color(hex: "#4ADE80"),
            warning: Color(hex: "#FBBF24"), danger: Color(hex: "#F87171"), isDark: true
        )
    )

    static let sunset = AppTheme(
        id: "sunset",
        name: "落日",
        light: ThemePalette(
            background: Color(hex: "#FFF7ED"), card: Color(hex: "#FFFFFF"), cardSecondary: Color(hex: "#FFE8D6"),
            separator: Color(hex: "#F8D2B3"), label: Color(hex: "#431407"), secondaryLabel: Color(hex: "#98634B"),
            accent: Color(hex: "#EA580C"), accentSecondary: Color(hex: "#E11D48"), success: Color(hex: "#15803D"),
            warning: Color(hex: "#D97706"), danger: Color(hex: "#B91C1C"), isDark: false
        ),
        dark: ThemePalette(
            background: Color(hex: "#190B07"), card: Color(hex: "#2B130D"), cardSecondary: Color(hex: "#3C1B12"),
            separator: Color(hex: "#54261A"), label: Color(hex: "#FFF1E7"), secondaryLabel: Color(hex: "#C79A86"),
            accent: Color(hex: "#FB923C"), accentSecondary: Color(hex: "#FB7185"), success: Color(hex: "#4ADE80"),
            warning: Color(hex: "#FBBF24"), danger: Color(hex: "#F87171"), isDark: true
        )
    )

    static let violet = AppTheme(
        id: "violet",
        name: "星紫",
        light: ThemePalette(
            background: Color(hex: "#F7F4FF"), card: Color(hex: "#FFFFFF"), cardSecondary: Color(hex: "#ECE5FF"),
            separator: Color(hex: "#D8CCF7"), label: Color(hex: "#251244"), secondaryLabel: Color(hex: "#6E5A8E"),
            accent: Color(hex: "#7C3AED"), accentSecondary: Color(hex: "#C026D3"), success: Color(hex: "#059669"),
            warning: Color(hex: "#D97706"), danger: Color(hex: "#E11D48"), isDark: false
        ),
        dark: ThemePalette(
            background: Color(hex: "#10091F"), card: Color(hex: "#1D1334"), cardSecondary: Color(hex: "#2A1B4D"),
            separator: Color(hex: "#3C2868"), label: Color(hex: "#F5F0FF"), secondaryLabel: Color(hex: "#A794C7"),
            accent: Color(hex: "#A78BFA"), accentSecondary: Color(hex: "#E879F9"), success: Color(hex: "#34D399"),
            warning: Color(hex: "#FBBF24"), danger: Color(hex: "#FB7185"), isDark: true
        )
    )

    static let mint = AppTheme(
        id: "mint",
        name: "薄荷",
        light: ThemePalette(
            background: Color(hex: "#F0FBF7"), card: Color(hex: "#FFFFFF"), cardSecondary: Color(hex: "#DDF7EC"),
            separator: Color(hex: "#C2EEDD"), label: Color(hex: "#062D22"), secondaryLabel: Color(hex: "#4B8071"),
            accent: Color(hex: "#0D9488"), accentSecondary: Color(hex: "#0891B2"), success: Color(hex: "#16A34A"),
            warning: Color(hex: "#F59E0B"), danger: Color(hex: "#EF4444"), isDark: false
        ),
        dark: ThemePalette(
            background: Color(hex: "#041B16"), card: Color(hex: "#0B2B24"), cardSecondary: Color(hex: "#123C32"),
            separator: Color(hex: "#1D5043"), label: Color(hex: "#E8FFF7"), secondaryLabel: Color(hex: "#86B8AC"),
            accent: Color(hex: "#2DD4BF"), accentSecondary: Color(hex: "#22D3EE"), success: Color(hex: "#4ADE80"),
            warning: Color(hex: "#FBBF24"), danger: Color(hex: "#F87171"), isDark: true
        )
    )

    static let all: [AppTheme] = [system, graphite, ocean, forest, sunset, violet, mint]
}

extension Color {
    init(hex: String) {
        let cleaned = hex.replacingOccurrences(of: "#", with: "")
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let length = cleaned.count
        let red: Double
        let green: Double
        let blue: Double
        let alpha: Double

        if length == 8 {
            red = Double((value & 0xFF00_0000) >> 24) / 255
            green = Double((value & 0x00FF_0000) >> 16) / 255
            blue = Double((value & 0x0000_FF00) >> 8) / 255
            alpha = Double(value & 0x0000_00FF) / 255
        } else {
            red = Double((value & 0xFF00_00) >> 16) / 255
            green = Double((value & 0x00FF_00) >> 8) / 255
            blue = Double(value & 0x0000_FF) / 255
            alpha = 1
        }

        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}
