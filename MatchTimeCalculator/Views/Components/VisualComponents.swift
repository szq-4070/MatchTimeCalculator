import SwiftUI

struct CardView<Content: View>: View {
    @Environment(\.themePalette) private var palette
    let padding: CGFloat
    let content: Content

    init(padding: CGFloat = 18, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(palette.card)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(palette.separator.opacity(0.5), lineWidth: 1)
                    )
                    .shadow(color: palette.label.opacity(palette.isDark ? 0.18 : 0.08), radius: 18, x: 0, y: 10)
            )
    }
}

struct SectionHeaderView: View {
    let title: String
    let subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.title3.weight(.bold))
            if let subtitle {
                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct ProgressRingView: View {
    let progress: Double
    let lineWidth: CGFloat
    let color: Color
    let trackColor: Color

    init(progress: Double, lineWidth: CGFloat = 12, color: Color, trackColor: Color) {
        self.progress = progress
        self.lineWidth = lineWidth
        self.color = color
        self.trackColor = trackColor
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(trackColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            Circle()
                .trim(from: 0, to: max(0, min(1, progress)))
                .stroke(
                    AngularGradient(colors: [color, color.opacity(0.65)], center: .center),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
        }
    }
}

struct PressableButtonStyle: ButtonStyle {
    @Environment(MotionManager.self) private var motionManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.86 : 1)
            .animation(motionManager.quick(reduceMotion: reduceMotion), value: configuration.isPressed)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var color: Color

    @Environment(MotionManager.self) private var motionManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(color)
                    .shadow(color: color.opacity(configuration.isPressed ? 0.1 : 0.28), radius: configuration.isPressed ? 4 : 12, y: 6)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(motionManager.quick(reduceMotion: reduceMotion), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.themePalette) private var palette
    @Environment(MotionManager.self) private var motionManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(palette.accent)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(palette.accent.opacity(configuration.isPressed ? 0.18 : 0.12))
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(motionManager.quick(reduceMotion: reduceMotion), value: configuration.isPressed)
    }
}

struct ScoreButtonStyle: ButtonStyle {
    var color: Color

    @Environment(MotionManager.self) private var motionManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(color.opacity(configuration.isPressed ? 0.22 : 0.12))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(color.opacity(0.2), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(motionManager.quick(reduceMotion: reduceMotion), value: configuration.isPressed)
    }
}

enum TeamColorChoice: String, CaseIterable, Identifiable {
    case accent
    case accentSecondary
    case red
    case orange
    case yellow
    case green
    case blue
    case purple

    var id: String { rawValue }

    var title: String {
        switch self {
        case .accent: return "主色"
        case .accentSecondary: return "副色"
        case .red: return "红色"
        case .orange: return "橙色"
        case .yellow: return "黄色"
        case .green: return "绿色"
        case .blue: return "蓝色"
        case .purple: return "紫色"
        }
    }

    func color(using palette: ThemePalette) -> Color {
        switch self {
        case .accent: return palette.accent
        case .accentSecondary: return palette.accentSecondary
        case .red: return palette.danger
        case .orange: return palette.warning
        case .yellow: return palette.isDark ? Color(hex: "#FDE68A") : Color(hex: "#CA8A04")
        case .green: return palette.success
        case .blue: return palette.isDark ? Color(hex: "#60A5FA") : Color(hex: "#2563EB")
        case .purple: return palette.isDark ? Color(hex: "#C084FC") : Color(hex: "#9333EA")
        }
    }

    static func color(for name: String, palette: ThemePalette) -> Color {
        TeamColorChoice(rawValue: name)?.color(using: palette) ?? palette.accent
    }
}
