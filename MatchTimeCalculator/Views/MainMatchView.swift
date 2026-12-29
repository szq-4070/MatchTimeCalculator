import SwiftUI

struct MainMatchView: View {
    @Environment(MatchViewModel.self) private var viewModel
    @Environment(ThemeManager.self) private var themeManager
    @Environment(\.themePalette) private var palette
    @Environment(\.modelContext) private var modelContext
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var showTemplatePicker = false
    @State private var showLargeDisplay = false

    var body: some View {
        ScrollView {
            VStack(spacing: horizontalSizeClass == .regular ? 24 : 18) {
                headerView

                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 24) {
                        TimerDashboardView()
                            .frame(maxWidth: 520)
                        ScoreboardView()
                    }
                    .frame(maxWidth: 1200)

                    VStack(spacing: 18) {
                        TimerDashboardView()
                        ScoreboardView()
                    }
                }
            }
            .padding(.horizontal, horizontalSizeClass == .regular ? 28 : 16)
            .padding(.vertical, 18)
            .frame(maxWidth: 1280)
            .frame(maxWidth: .infinity)
        }
        .background(palette.background.ignoresSafeArea())
        .onAppear {
            viewModel.modelContext = modelContext
        }
        .sheet(isPresented: $showTemplatePicker) {
            TemplatePickerView()
        }
        .fullScreenCover(isPresented: $showLargeDisplay) {
            LargeDisplayView()
        }
        .onChange(of: Int(viewModel.controller.remainingTime)) { _, _ in
            viewModel.liveActivityUpdateIfNeeded()
        }
        .onChange(of: viewModel.controller.isPaused) { _, _ in
            viewModel.liveActivityUpdateIfNeeded()
        }
        .onChange(of: viewModel.controller.isRunning) { _, _ in
            viewModel.liveActivityUpdateIfNeeded()
        }
    }

    private var headerView: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("正计时计算器")
                    .font(.largeTitle.bold())
                    .foregroundStyle(palette.label)
                Text(viewModel.controller.templateName)
                    .font(.headline)
                    .foregroundStyle(palette.secondaryLabel)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                showTemplatePicker = true
            } label: {
                Label("模板", systemImage: "sportscourt")
                    .font(.headline)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(palette.card)
                    .clipShape(Capsule())
            }
            .buttonStyle(PressableButtonStyle())

            Button {
                showLargeDisplay = true
            } label: {
                Label("大屏", systemImage: "arrow.up.left.and.arrow.down.right")
                    .font(.headline)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(palette.card)
                    .clipShape(Capsule())
            }
            .buttonStyle(PressableButtonStyle())
            .accessibilityLabel("打开大屏比赛模式")
        }
    }
}
