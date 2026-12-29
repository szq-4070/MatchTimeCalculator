import ActivityKit
import Foundation

struct LiveActivityService {
    func start(matchID: UUID, controller: MatchController) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = MatchActivityAttributes(matchID: matchID.uuidString)
        let content = ActivityContent(
            state: contentState(from: controller),
            staleDate: Date().addingTimeInterval(60)
        )

        do {
            _ = try Activity.request(attributes: attributes, content: content, pushType: nil)
        } catch {
            // Live Activity 不可用时保留应用内完整体验。
        }
    }

    func update(matchID: UUID, controller: MatchController) {
        let state = contentState(from: controller)
        let content = ActivityContent(
            state: state,
            staleDate: Date().addingTimeInterval(state.isFinished ? 60 : max(15, min(60, state.remainingTime)))
        )

        Task {
            for activity in Activity<MatchActivityAttributes>.activities where activity.attributes.matchID == matchID.uuidString {
                await activity.update(content)
            }
        }
    }

    func end(matchID: UUID, controller: MatchController) {
        let state = contentState(from: controller)
        let content = ActivityContent(state: state, staleDate: nil)

        Task {
            for activity in Activity<MatchActivityAttributes>.activities where activity.attributes.matchID == matchID.uuidString {
                await activity.end(content, dismissalPolicy: .immediate)
            }
        }
    }

    private func contentState(from controller: MatchController) -> MatchActivityAttributes.ContentState {
        let home = controller.team(for: .home)
        let away = controller.team(for: .away)
        let remaining = max(0, controller.remainingTime)
        return MatchActivityAttributes.ContentState(
            homeName: home?.name ?? "主队",
            awayName: away?.name ?? "客队",
            homeScore: home?.score ?? 0,
            awayScore: away?.score ?? 0,
            periodName: controller.currentPeriod.title,
            periodIndex: controller.currentPeriodIndex + 1,
            totalPeriods: max(1, controller.periods.count),
            remainingTime: remaining,
            endDate: Date().addingTimeInterval(remaining),
            isPaused: controller.isPaused || !controller.isRunning,
            isFinished: controller.isMatchEnded
        )
    }
}
