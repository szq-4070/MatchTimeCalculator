import SwiftUI

struct RoundSelectorView: View {
    @Environment(MatchViewModel.self) private var viewModel
    @Environment(MotionManager.self) private var motionManager
    @Environment(\.themePalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(viewModel.controller.periods.indices, id: \.self) { index in
                    periodButton(index: index, period: viewModel.controller.periods[index])
                }
            }
            .padding(.horizontal, 2)
            .padding(.vertical, 2)
        }
        .accessibilityLabel("比赛段落选择")
    }

    private func periodButton(index: Int, period: PeriodTemplate) -> some View {
        let isCurrent = index == viewModel.controller.currentPeriodIndex
        let isCompleted = viewModel.controller.isMatchEnded || index < viewModel.controller.currentPeriodIndex

        return Button {
            viewModel.goToPeriod(index)
        } label: {
            VStack(spacing: 4) {
                Text(period.title)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                Text(period.duration.clockText)
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(isCurrent ? Color.white.opacity(0.82) : palette.secondaryLabel)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isCurrent ? palette.accent : isCompleted ? palette.success.opacity(0.14) : palette.cardSecondary)
            )
            .foregroundStyle(isCurrent ? .white : isCompleted ? palette.success : palette.label)
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isCurrent ? palette.accent : palette.separator.opacity(0.55), lineWidth: 1)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .animation(motionManager.quick(reduceMotion: reduceMotion), value: isCurrent)
    }
}
