import Foundation
import SwiftUI

@Observable
final class ThemeManager {
    var selectedThemeID: String {
        didSet {
            UserDefaults.standard.set(selectedThemeID, forKey: AppSettings.selectedThemeID)
        }
    }

    init() {
        selectedThemeID = UserDefaults.standard.string(forKey: AppSettings.selectedThemeID) ?? AppTheme.system.id
    }

    var currentTheme: AppTheme {
        AppTheme.all.first(where: { $0.id == selectedThemeID }) ?? .system
    }

    var tint: Color {
        currentTheme.tint
    }

    func palette(for colorScheme: ColorScheme) -> ThemePalette {
        colorScheme == .dark ? currentTheme.dark : currentTheme.light
    }

    func darkPalette() -> ThemePalette {
        currentTheme.dark
    }
}

private struct ThemePaletteKey: EnvironmentKey {
    static let defaultValue: ThemePalette = .systemLight
}

extension EnvironmentValues {
    var themePalette: ThemePalette {
        get { self[ThemePaletteKey.self] }
        set { self[ThemePaletteKey.self] = newValue }
    }
}
