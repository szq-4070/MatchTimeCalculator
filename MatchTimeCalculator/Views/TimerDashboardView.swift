import SwiftUI

struct TimerDashboardView: View {
    @Environment(MatchViewModel.self) private var viewModel
    @Environment(MotionManager.self) private var motionManager
    @Environment(\.themePalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var showResetConfirmation = false
    @State private var showTimePad = false

    var body: some View {
        CardView {
            VStack(spacing: 18) {
                RoundSelectorView()

                HStack(spacing: 20) {
                    timerRing
                    timerTextStack
                }

                controlButtons
            }
        }
        .sheet(isPresented: $showTimePad) {
            TimeInputPadView(
                initialSeconds: Int(viewModel.controller.currentPeriodDuration),
                title: "设置 \(viewModel.controller.currentPeriod.title) 时长"
            ) { seconds in
                viewModel.setPeriodDuration(TimeInterval(seconds))
            }
        }
        .confirmationDialog("重置当前比赛？", isPresented: $showResetConfirmation, titleVisibility: .visible) {
            Button("重置比赛", role: .destructive) {
                viewModel.resetMatch()
            }
            Button("取消", role: .cancel) {}
        }
    }

    private var timerRing: some View {
        ZStack {
            ProgressRingView(
                progress: viewModel.controller.currentPeriodProgress,
                lineWidth: 13,
                color: statusColor,
                trackColor: palette.cardSecondary
            )
            .frame(width: 132, height: 132)
            .animation(motionManager.standard(reduceMotion: reduceMotion), value: viewModel.controller.currentPeriodProgress)

            VStack(spacing: 2) {
                Text("\(viewModel.controller.currentPeriodIndex + 1)")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(palette.label)
                Text("当前段")
                    .font(.caption)
                    .foregroundStyle(palette.secondaryLabel)
            }
        }
        .overlay {
            if viewModel.controller.isRunning, !viewModel.controller.isPaused, viewModel.controller.remainingTime <= 10 {
                Circle()
                    .stroke(statusColor.opacity(0.25), lineWidth: 18)
                    .scaleEffect(reduceMotion ? 1 : 1.03)
                    .blur(radius: 5)
                    .allowsHitTesting(false)
            }
        }
    }

    private var timerTextStack: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.controller.currentPeriod.title)
                .font(.headline)
                .foregroundStyle(palette.secondaryLabel)

            Text(viewModel.controller.remainingTime.clockText)
                .font(.system(size: 54, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(statusColor)
                .lineLimit(1)
                .minimumScaleFactor(0.55)
                .contentTransition(.numericText(countsDown: true))
                .animation(motionManager.quick(reduceMotion: reduceMotion), value: Int(viewModel.controller.remainingTime))

            HStack(spacing: 8) {
                statusPill
                Text("总计 \(viewModel.controller.elapsedTime.clockText)")
                    .font(.subheadline)
                    .foregroundStyle(palette.secondaryLabel)
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var statusPill: some View {
        Text(statusText)
            .font(.caption.bold())
            .foregroundStyle(statusColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(statusColor.opacity(0.13), in: Capsule())
    }

    private var controlButtons: some View {
        VStack(spacing: 12) {
            Button(action: viewModel.togglePrimaryState) {
                Label(primaryButtonTitle, systemImage: primaryButtonIcon)
            }
            .buttonStyle(PrimaryButtonStyle(color: primaryButtonColor))

            HStack(spacing: 10) {
                Button {
                    viewModel.previousPeriod()
                } label: {
                    Label("上一段", systemImage: "chevron.left")
                }
                .buttonStyle(SecondaryButtonStyle())
                .disabled(viewModel.controller.currentPeriodIndex == 0)

                Button {
                    viewModel.nextPeriod()
                } label: {
                    Label("下一段", systemImage: "chevron.right")
                }
                .buttonStyle(SecondaryButtonStyle())

                Button {
                    showTimePad = true
                } label: {
                    Label("时长", systemImage: "slider.horizontal.3")
                }
                .buttonStyle(SecondaryButtonStyle())
            }

            HStack(spacing: 10) {
                Button(role: .destructive) {
                    showResetConfirmation = true
                } label: {
                    Label("重置", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(SecondaryButtonStyle())

                Button(action: viewModel.finishMatch) {
                    Label("结束并保存", systemImage: "checkmark.circle")
                }
                .buttonStyle(SecondaryButtonStyle())
                .disabled(!viewModel.controller.isMatchStarted || viewModel.controller.isMatchEnded)
            }
        }
    }

    private var statusText: String {
        if viewModel.controller.isMatchEnded { return "已结束" }
        if viewModel.controller.isPaused { return "已暂停" }
        if viewModel.controller.isRunning { return "进行中" }
        return viewModel.controller.isMatchStarted ? "待继续" : "未开始"
    }

    private var statusColor: Color {
        if viewModel.controller.isMatchEnded { return palette.success }
        if viewModel.controller.isPaused { return palette.warning }
        if viewModel.controller.isRunning {
            return viewModel.controller.remainingTime <= 10 ? palette.danger : palette.accent
        }
        return palette.secondaryLabel
    }

    private var primaryButtonTitle: String {
        if viewModel.controller.isRunning, !viewModel.controller.isPaused { return "暂停" }
        if viewModel.controller.isPaused { return "继续" }
        return "开始比赛"
    }

    private var primaryButtonIcon: String {
        if viewModel.controller.isRunning, !viewModel.controller.isPaused { return "pause.fill" }
        return "play.fill"
    }

    private var primaryButtonColor: Color {
        if viewModel.controller.isRunning, !viewModel.controller.isPaused { return palette.warning }
        return palette.accent
    }
}
