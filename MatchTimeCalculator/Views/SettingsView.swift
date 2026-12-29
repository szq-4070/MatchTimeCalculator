import ActivityKit
import SwiftUI
import UIKit

struct SettingsView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(MotionManager.self) private var motionManager
    @Environment(\.themePalette) private var palette

    @AppStorage(AppSettings.hapticsEnabled) private var hapticsEnabled = true
    @AppStorage(AppSettings.soundEnabled) private var soundEnabled = false
    @AppStorage(AppSettings.largeDisplayShowsFouls) private var largeDisplayShowsFouls = true

    @State private var liveActivitiesEnabled = ActivityAuthorizationInfo().areActivitiesEnabled

    var body: some View {
        NavigationStack {
            Form {
                themeSection
                motionSection
                feedbackSection
                liveActivitySection
                dataSection
            }
            .navigationTitle("设置")
            .scrollContentBackground(.hidden)
            .background(palette.background.ignoresSafeArea())
            .onAppear {
                liveActivitiesEnabled = ActivityAuthorizationInfo().areActivitiesEnabled
            }
        }
    }

    private var themeSection: some View {
        Section("主题") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 88), spacing: 12)], spacing: 12) {
                ForEach(AppTheme.all) { theme in
                    let selected = theme.id == themeManager.selectedThemeID
                    Button {
                        themeManager.selectedThemeID = theme.id
                    } label: {
                        VStack(spacing: 8) {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [theme.light.accent, theme.dark.accent],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(height: 56)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(selected ? palette.label : Color.clear, lineWidth: selected ? 3 : 0)
                                )

                            Text(theme.name)
                                .font(.caption.bold())
                                .foregroundStyle(selected ? palette.label : palette.secondaryLabel)
                        }
                    }
                    .buttonStyle(PressableButtonStyle())
                    .accessibilityLabel("主题：\(theme.name)")
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var motionSection: some View {
        Section("动效") {
            ForEach(MotionPreset.allCases) { preset in
                Button {
                    motionManager.preset = preset
                } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(preset.title)
                                .font(.headline)
                                .foregroundStyle(palette.label)
                            Text(preset.subtitle)
                                .font(.caption)
                                .foregroundStyle(palette.secondaryLabel)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        if motionManager.preset == preset {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(palette.accent)
                        }
                    }
                    .contentShape(Rectangle())
                }
            }
        }
    }

    private var feedbackSection: some View {
        Section("提醒与反馈") {
            Toggle("触觉反馈", isOn: $hapticsEnabled)
            Toggle("提示音", isOn: $soundEnabled)
            Toggle("大屏模式显示犯规与暂停", isOn: $largeDisplayShowsFouls)
        }
    }

    private var liveActivitySection: some View {
        Section("灵动岛与实时活动") {
            HStack {
                Text("系统实时活动")
                Spacer()
                Label(
                    liveActivitiesEnabled ? "可用" : "不可用",
                    systemImage: liveActivitiesEnabled ? "checkmark.circle.fill" : "exclamationmark.triangle"
                )
                .foregroundStyle(liveActivitiesEnabled ? palette.success : palette.warning)
            }

            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            } label: {
                Text("打开系统通知设置")
            }
        }
    }

    private var dataSection: some View {
        Section("数据") {
            Label("比赛记录仅保存在本机", systemImage: "internaldrive")
                .font(.subheadline)
                .foregroundStyle(palette.secondaryLabel)

            NavigationLink {
                HistoryView()
            } label: {
                Label("历史记录与 CSV 导出", systemImage: "clock.arrow.circlepath")
            }
        }
    }
}
