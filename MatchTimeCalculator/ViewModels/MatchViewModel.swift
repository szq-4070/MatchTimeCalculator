import Foundation
import SwiftData

@Observable
final class MatchViewModel {
    var selectedTemplateID: UUID {
        didSet {
            UserDefaults.standard.set(selectedTemplateID.uuidString, forKey: AppSettings.selectedTemplateID)
        }
    }

    private(set) var controller: MatchController
    private(set) var currentMatchID: UUID
    private(set) var currentEvents: [ScoreEvent]

    var modelContext: ModelContext?

    @ObservationIgnored private let liveActivity = LiveActivityService()
    @ObservationIgnored private let notifications = NotificationService()

    init() {
        let storedID = UserDefaults.standard.string(forKey: AppSettings.selectedTemplateID)
        let templateID = storedID.flatMap(UUID.init(uuidString:)) ?? MatchTemplate.basketball.id
        selectedTemplateID = templateID
        controller = MatchController(template: MatchTemplate.named(templateID))
        currentMatchID = UUID()
        currentEvents = []
        bindController()
    }

    func applyTemplate(_ template: MatchTemplate) {
        selectedTemplateID = template.id
        prepareNewMatch(template: template)
    }

    func prepareNewMatch(template: MatchTemplate? = nil) {
        deleteEvents(for: currentMatchID)
        currentMatchID = UUID()
        currentEvents = []
        controller = MatchController(template: template ?? MatchTemplate.named(selectedTemplateID))
        bindController()
    }

    func togglePrimaryState() {
        if controller.isRunning, !controller.isPaused {
            pauseMatch()
        } else if controller.isPaused {
            resumeMatch()
        } else {
            startMatch()
        }
    }

    func startMatch() {
        if controller.isMatchEnded {
            prepareNewMatch()
        }
        if controller.isPaused {
            resumeMatch()
            return
        }
        guard !controller.isRunning else { return }
        controller.start()
        HapticService.success()
        liveActivity.start(matchID: currentMatchID, controller: controller)
        notifications.requestAuthorizationIfNeeded { [weak self] _ in
            guard let self else { return }
            self.notifications.schedule(matchID: self.currentMatchID, controller: self.controller)
        }
    }

    func pauseMatch() {
        controller.pause()
        HapticService.lightImpact()
        liveActivity.update(matchID: currentMatchID, controller: controller)
        notifications.cancel(matchID: currentMatchID)
    }

    func resumeMatch() {
        guard controller.isPaused else { return }
        controller.resume()
        HapticService.success()
        liveActivity.update(matchID: currentMatchID, controller: controller)
        notifications.schedule(matchID: currentMatchID, controller: controller)
    }

    func resetMatch() {
        controller.reset()
        deleteEvents(for: currentMatchID)
        currentEvents = []
        HapticService.warning()
        liveActivity.end(matchID: currentMatchID, controller: controller)
        notifications.cancel(matchID: currentMatchID)
    }

    func finishMatch() {
        controller.finishMatch()
    }

    func nextPeriod() {
        controller.nextPeriod()
        afterControllerChange(feedback: .selection)
    }

    func previousPeriod() {
        controller.previousPeriod()
        afterControllerChange(feedback: .selection)
    }

    func goToPeriod(_ index: Int) {
        controller.goToPeriod(index)
        afterControllerChange(feedback: .selection)
    }

    func setPeriodDuration(_ duration: TimeInterval) {
        controller.setPeriodDuration(duration)
        afterControllerChange(feedback: .selection)
    }

    func addScore(teamID: UUID, action: ScoreAction) {
        controller.addScore(teamID: teamID, action: action)
        persistEvent(teamID: teamID, title: action.title, points: action.points)
        afterControllerChange(feedback: .mark)
    }

    func addFoul(teamID: UUID) {
        controller.addFoul(teamID: teamID)
        persistEvent(teamID: teamID, title: "犯规", points: 0)
        afterControllerChange(feedback: .selection)
    }

    func removeFoul(teamID: UUID) {
        controller.removeFoul(teamID: teamID)
        persistEvent(teamID: teamID, title: "撤销犯规", points: 0)
        afterControllerChange(feedback: .selection)
    }

    func useTimeout(teamID: UUID) {
        controller.useTimeout(teamID: teamID)
        persistEvent(teamID: teamID, title: "暂停", points: 0)
        afterControllerChange(feedback: .selection)
    }

    func restoreTimeout(teamID: UUID) {
        controller.restoreTimeout(teamID: teamID)
        persistEvent(teamID: teamID, title: "撤销暂停", points: 0)
        afterControllerChange(feedback: .selection)
    }

    func renameTeam(_ teamID: UUID, name: String) {
        controller.renameTeam(teamID, name: name)
        liveActivity.update(matchID: currentMatchID, controller: controller)
    }

    func setTeamColor(_ teamID: UUID, colorName: String) {
        controller.setTeamColor(teamID, colorName: colorName)
    }

    func liveActivityUpdateIfNeeded() {
        guard controller.isMatchStarted, !controller.isMatchEnded else { return }
        liveActivity.update(matchID: currentMatchID, controller: controller)
    }

    private func bindController() {
        controller.onPeriodEnd = { [weak self] in
            guard let self else { return }
            HapticService.warning()
            HapticService.playEndSound()
            self.liveActivity.update(matchID: self.currentMatchID, controller: self.controller)
            self.notifications.schedule(matchID: self.currentMatchID, controller: self.controller)
        }

        controller.onMatchFinish = { [weak self] in
            guard let self else { return }
            HapticService.success()
            HapticService.playEndSound()
            self.liveActivity.end(matchID: self.currentMatchID, controller: self.controller)
            self.notifications.cancel(matchID: self.currentMatchID)
            self.saveCurrentMatch()
        }
    }

    private func afterControllerChange(feedback: FeedbackKind) {
        switch feedback {
        case .selection:
            HapticService.selectionChanged()
        case .mark:
            HapticService.lightImpact()
            HapticService.playMarkSound()
        }
        liveActivity.update(matchID: currentMatchID, controller: controller)
    }

    private func persistEvent(teamID: UUID, title: String, points: Int) {
        guard
            let team = controller.team(for: teamID),
            let context = modelContext
        else { return }

        let event = ScoreEvent(
            matchID: currentMatchID,
            teamSide: team.side,
            actionTitle: title,
            points: points,
            periodIndex: controller.currentPeriodIndex
        )
        currentEvents.append(event)
        context.insert(event)
        try? context.save()
    }

    private func deleteEvents(for matchID: UUID) {
        guard let context = modelContext else { return }
        var descriptor = FetchDescriptor<ScoreEvent>(predicate: #Predicate { $0.matchID == matchID })
        descriptor.fetchLimit = 5000
        guard let events = try? context.fetch(descriptor) else { return }
        for event in events {
            context.delete(event)
        }
        try? context.save()
    }

    private func saveCurrentMatch() {
        guard
            let context = modelContext,
            let startedAt = controller.startedAt
        else { return }

        let home = controller.team(for: .home)
        let away = controller.team(for: .away)
        let completed = controller.isMatchEnded
            ? controller.periods.count
            : min(controller.periods.count, controller.currentPeriodIndex + (controller.remainingTime <= 0 ? 1 : 0))

        let record = MatchRecord(
            templateName: controller.templateName,
            startedAt: startedAt,
            endedAt: controller.endedAt ?? Date(),
            totalDuration: controller.elapsedTime,
            homeTeamName: home?.name ?? "主队",
            awayTeamName: away?.name ?? "客队",
            homeTeamScore: home?.score ?? 0,
            awayTeamScore: away?.score ?? 0,
            completedPeriods: completed,
            totalPeriods: controller.periods.count,
            eventSummary: eventSummaryText()
        )
        context.insert(record)
        try? context.save()
    }

    private func eventSummaryText() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "HH:mm:ss"

        return currentEvents
            .sorted { $0.timestamp < $1.timestamp }
            .map { event in
                let teamName = controller.team(for: event.teamSide)?.name ?? (event.teamSide == .home ? "主队" : "客队")
                let period = controller.periods.indices.contains(event.periodIndex)
                    ? controller.periods[event.periodIndex].title
                    : "第 \(event.periodIndex + 1) 段"
                return "\(formatter.string(from: event.timestamp)) \(period) \(teamName) \(event.actionTitle)"
            }
            .joined(separator: "\n")
    }
}

private enum FeedbackKind {
    case selection
    case mark
}
