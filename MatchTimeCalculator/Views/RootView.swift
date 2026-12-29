import SwiftUI

enum AppSection: String, CaseIterable, Identifiable {
    case match
    case history
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .match: return "比赛"
        case .history: return "历史"
        case .settings: return "设置"
        }
    }

    var imageName: String {
        switch self {
        case .match: return "timer"
        case .history: return "clock.arrow.circlepath"
        case .settings: return "gearshape"
        }
    }
}

struct RootView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(MotionManager.self) private var motionManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var section: AppSection = .match

    var body: some View {
        let palette = themeManager.palette(for: colorScheme)

        Group {
            if horizontalSizeClass == .regular {
                NavigationSplitView {
                    SidebarView(selection: $section)
                } detail: {
                    detailView(for: section)
                }
            } else {
                TabView(selection: $section) {
                    MainMatchView()
                        .tabItem {
                            Label(AppSection.match.title, systemImage: AppSection.match.imageName)
                        }
                        .tag(AppSection.match)

                    HistoryView()
                        .tabItem {
                            Label(AppSection.history.title, systemImage: AppSection.history.imageName)
                        }
                        .tag(AppSection.history)

                    SettingsView()
                        .tabItem {
                            Label(AppSection.settings.title, systemImage: AppSection.settings.imageName)
                        }
                        .tag(AppSection.settings)
                }
            }
        }
        .background(palette.background.ignoresSafeArea())
        .environment(\.themePalette, palette)
        .tint(palette.accent)
        .animation(motionManager.standard(reduceMotion: reduceMotion), value: themeManager.selectedThemeID)
    }

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @ViewBuilder
    private func detailView(for section: AppSection) -> some View {
        switch section {
        case .match:
            MainMatchView()
        case .history:
            HistoryView()
        case .settings:
            SettingsView()
        }
    }
}

private struct SidebarView: View {
    @Binding var selection: AppSection

    var body: some View {
        List(AppSection.allCases) { section in
            Button {
                withAnimation(.spring(response: 0.25, dampingFraction: 1.0)) {
                    selection = section
                }
            } label: {
                Label(section.title, systemImage: section.imageName)
                    .font(.headline)
                    .padding(.vertical, 4)
            }
            .listRowSeparator(.hidden)
        }
        .navigationTitle("正计时计算器")
        .listStyle(.plain)
    }
}
