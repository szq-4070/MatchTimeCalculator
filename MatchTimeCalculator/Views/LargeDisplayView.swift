import SwiftUI

struct LargeDisplayView: View {
    @Environment(MatchViewModel.self) private var viewModel
    @Environment(ThemeManager.self) private var themeManager
    @Environment(\.dismiss) private var dismiss
    @AppStorage(AppSettings.largeDisplayShowsFouls) private var showsDetails = true

    var body: some View {
        let palette = themeManager.darkPalette()

        ZStack {
            palette.background.ignoresSafeArea()

            GeometryReader { proxy in
                if proxy.size.width > proxy.size.height {
                    landscapeLayout(palette: palette)
                } else {
                    portraitLayout(palette: palette)
                }
            }
        }
        .environment(\.themePalette, palette)
        .preferredColorScheme(.dark)
        .statusBarHidden(true)
    }

    private func portraitLayout(palette: ThemePalette) -> some View {
        VStack(spacing: 28) {
            topBar(palette: palette)
            timerBlock(palette: palette)
            scoreBlock(palette: palette)
            controls(palette: palette)
            Spacer(minLength: 0)
        }
        .padding(28)
    }

    private func landscapeLayout(palette: ThemePalette) -> some View {
        HStack(spacing: 32) {
            VStack(spacing: 18) {
                topBar(palette: palette)
                timerBlock(palette: palette)
                controls(palette: palette)
            }
            .frame(maxWidth: .infinity)

            scoreBlock(palette: palette)
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 34)
        .padding(.vertical, 24)
    }

    private func topBar(palette: ThemePalette) -> some View {
        HStack {
            Text(viewModel.controller.templateName)
                .font(.headline)
                .foregroundStyle(palette.secondaryLabel)

            Spacer()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.title3.weight(.bold))
                    .frame(width: 44, height: 44)
                    .background(palette.card, in: Circle())
                    .foregroundStyle(palette.label)
            }
            .buttonStyle(PressableButtonStyle())
            .accessibilityLabel("退出大屏模式")
        }
    }

    private func timerBlock(palette: ThemePalette) -> some View {
        VStack(spacing: 10) {
            Text(viewModel.controller.currentPeriod.title)
                .font(.title2.bold())
                .foregroundStyle(palette.secondaryLabel)

            Text(viewModel.controller.remainingTime.clockText)
                .font(.system(size: 112, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(timerColor(palette: palette))
                .lineLimit(1)
                .minimumScaleFactor(0.38)
                .contentTransition(.numericText(countsDown: true))

            Text(statusText)
                .font(.headline)
                .foregroundStyle(timerColor(palette: palette))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(timerColor(palette: palette).opacity(0.14), in: Capsule())
        }
        .frame(maxWidth: .infinity)
    }

    private func scoreBlock(palette: ThemePalette) -> some View {
        HStack(spacing: 30) {
            ForEach(viewModel.controller.teams) { team in
                VStack(spacing: 6) {
                    Text(team.name)
                        .font(.title3.bold())
                        .foregroundStyle(palette.secondaryLabel)
                        .lineLimit(1)
                    Text("\(team.score)")
                        .font(.system(size: 88, weight: .bold, design: .rounded))
                        .foregroundStyle(teamColor(team: team, palette: palette))
                        .contentTransition(.numericText())
                    Text(team.side == .home ? "主队" : "客队")
                        .font(.headline)
                        .foregroundStyle(teamColor(team: team, palette: palette))

                    if showsDetails {
                        HStack(spacing: 14) {
                            if viewModel.controller.canTrackFouls {
                                Label("\(team.fouls)", systemImage: "exclamationmark.triangle")
                                    .foregroundStyle(palette.warning)
                            }
                            if viewModel.controller.canUseTimeout {
                                Label("\(team.timeoutsUsed)/\(viewModel.controller.maxTimeouts)", systemImage: "pause.circle")
                                    .foregroundStyle(palette.accentSecondary)
                            }
                        }
                        .font(.headline)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 22)
        .padding(.horizontal, 18)
        .background(palette.card.opacity(0.82), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func controls(palette: ThemePalette) -> some View {
        HStack(spacing: 14) {
            Button(action: viewModel.togglePrimaryState) {
                Label(primaryTitle, systemImage: primaryIcon)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle(color: primaryColor(palette: palette)))

            Button {
                viewModel.resetMatch()
            } label: {
                Label("重置", systemImage: "arrow.counterclockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryButtonStyle())
        }
    }

    private var statusText: String {
        if viewModel.controller.isMatchEnded { return "比赛结束" }
        if viewModel.controller.isPaused { return "已暂停" }
        if viewModel.controller.isRunning { return "进行中" }
        return "未开始"
    }

    private func timerColor(palette: ThemePalette) -> Color {
        if viewModel.controller.isMatchEnded { return palette.success }
        if viewModel.controller.isPaused { return palette.warning }
        if viewModel.controller.isRunning, viewModel.controller.remainingTime <= 10 { return palette.danger }
        return palette.accent
    }

    private func teamColor(team: TeamState, palette: ThemePalette) -> Color {
        TeamColorChoice.color(for: team.colorName, palette: palette)
    }

    private var primaryTitle: String {
        if viewModel.controller.isRunning, !viewModel.controller.isPaused { return "暂停" }
        if viewModel.controller.isPaused { return "继续" }
        return "开始"
    }

    private var primaryIcon: String {
        if viewModel.controller.isRunning, !viewModel.controller.isPaused { return "pause.fill" }
        return "play.fill"
    }

    private func primaryColor(palette: ThemePalette) -> Color {
        if viewModel.controller.isRunning, !viewModel.controller.isPaused { return palette.warning }
        return palette.accent
    }
}
