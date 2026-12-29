import ActivityKit
import SwiftUI
import WidgetKit

@main
struct MatchTimeCalculatorWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MatchActivityAttributes.self) { context in
            MatchLiveActivityView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    DynamicIslandTeamView(
                        name: context.state.homeName,
                        score: context.state.homeScore,
                        alignment: .leading
                    )
                }

                DynamicIslandExpandedRegion(.trailing) {
                    DynamicIslandTeamView(
                        name: context.state.awayName,
                        score: context.state.awayScore,
                        alignment: .trailing
                    )
                }

                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 2) {
                        Text(context.state.periodName)
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                        Text("\(context.state.periodIndex)/\(context.state.totalPeriods)")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }

                DynamicIslandExpandedRegion(.bottom) {
                    HStack(spacing: 10) {
                        DynamicIslandTimerView(state: context.state)
                            .font(.title2.bold().monospacedDigit())

                        Text(context.state.isFinished ? "已结束" : context.state.isPaused ? "已暂停" : "进行中")
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.white.opacity(0.14), in: Capsule())
                    }
                    .frame(maxWidth: .infinity)
                }
            } compactLeading: {
                Image(systemName: context.state.isPaused ? "pause.fill" : "timer")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(context.state.isFinished ? .green : context.state.isPaused ? .orange : .cyan)
            } compactTrailing: {
                DynamicIslandTimerView(state: context.state)
                    .font(.caption.bold().monospacedDigit())
                    .frame(width: 48, alignment: .trailing)
            } minimal: {
                Image(systemName: context.state.isFinished ? "checkmark" : context.state.isPaused ? "pause.fill" : "timer")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(context.state.isFinished ? .green : context.state.isPaused ? .orange : .cyan)
            }
        }
    }
}

private struct MatchLiveActivityView: View {
    let context: ActivityViewContext<MatchActivityAttributes>
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let palette = ActivityPalette.palette(for: colorScheme)
        let state = context.state

        VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(state.periodName)
                        .font(.headline)
                    Text("\(state.periodIndex) / \(state.totalPeriods)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(palette.secondaryLabel)
                }

                Spacer()

                Text(state.isFinished ? "已结束" : state.isPaused ? "已暂停" : "进行中")
                    .font(.caption.bold())
                    .foregroundStyle(statusColor(palette: palette))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(statusColor(palette: palette).opacity(0.14), in: Capsule())
            }

            DynamicIslandTimerView(state: state)
                .font(.system(size: 48, weight: .bold, design: .rounded).monospacedDigit())
                .foregroundStyle(statusColor(palette: palette))
                .lineLimit(1)
                .minimumScaleFactor(0.55)

            HStack(spacing: 18) {
                LockScreenScoreView(name: state.homeName, score: state.homeScore)
                Text(":")
                    .font(.title3.bold().monospacedDigit())
                    .foregroundStyle(palette.secondaryLabel)
                LockScreenScoreView(name: state.awayName, score: state.awayScore)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(palette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .padding(18)
        .background(palette.background)
    }

    private func statusColor(palette: ActivityPalette) -> Color {
        if context.state.isFinished { return palette.success }
        if context.state.isPaused { return palette.warning }
        if context.state.remainingTime <= 10 { return palette.danger }
        return palette.accent
    }
}

private struct LockScreenScoreView: View {
    let name: String
    let score: Int

    var body: some View {
        VStack(spacing: 3) {
            Text(name)
                .font(.caption.weight(.semibold))
                .lineLimit(1)
            Text("\(score)")
                .font(.title.bold().monospacedDigit())
        }
        .frame(maxWidth: .infinity)
    }
}

private struct DynamicIslandTeamView: View {
    let name: String
    let score: Int
    let alignment: HorizontalAlignment

    var body: some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(name)
                .font(.caption.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.65)
            Text("\(score)")
                .font(.title3.bold().monospacedDigit())
        }
        .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
        .padding(.horizontal, 6)
    }
}

private struct DynamicIslandTimerView: View {
    let state: MatchActivityAttributes.ContentState

    var body: some View {
        if state.isPaused || state.isFinished {
            Text(clockText(for: state.remainingTime))
        } else {
            Text(timerInterval: state.endDate, countsDown: true)
        }
    }
}

private func clockText(for interval: TimeInterval) -> String {
    let value = max(0, Int(ceil(interval)))
    let hours = value / 3600
    let minutes = (value % 3600) / 60
    let seconds = value % 60
    if hours > 0 {
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
    return String(format: "%02d:%02d", minutes, seconds)
}

private struct ActivityPalette {
    var background: Color
    var card: Color
    var label: Color
    var secondaryLabel: Color
    var accent: Color
    var warning: Color
    var danger: Color
    var success: Color

    static func palette(for colorScheme: ColorScheme) -> ActivityPalette {
        if colorScheme == .dark {
            return ActivityPalette(
                background: Color(.systemBackground),
                card: Color(.secondarySystemBackground),
                label: Color(.label),
                secondaryLabel: Color(.secondaryLabel),
                accent: Color.cyan,
                warning: Color.orange,
                danger: Color.red,
                success: Color.green
            )
        }
        return ActivityPalette(
            background: Color(.systemBackground),
            card: Color(.secondarySystemBackground),
            label: Color(.label),
            secondaryLabel: Color(.secondaryLabel),
            accent: Color.blue,
            warning: Color.orange,
            danger: Color.red,
            success: Color.green
        )
    }
}
