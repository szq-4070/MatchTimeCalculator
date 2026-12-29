import Foundation

@Observable
final class MatchController {
    let templateID: UUID
    let templateName: String
    var periods: [PeriodTemplate]
    var scoreActions: [ScoreAction]
    var maxTimeouts: Int
    var maxFouls: Int
    var allowsNegativeScore: Bool
    var teams: [TeamState]

    private(set) var currentPeriodIndex: Int
    private(set) var periodBaseRemaining: TimeInterval
    private(set) var totalBaseElapsed: TimeInterval
    private(set) var startedAt: Date?
    private(set) var endedAt: Date?
    private(set) var tickDate = Date()

    var isRunning = false
    var isPaused = false

    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored var onPeriodEnd: (() -> Void)?
    @ObservationIgnored var onMatchFinish: (() -> Void)?

    init(template: MatchTemplate) {
        templateID = template.id
        templateName = template.name
        periods = template.periods
        scoreActions = template.scoreActions
        maxTimeouts = template.maxTimeouts
        maxFouls = template.maxFouls
        allowsNegativeScore = template.allowsNegativeScore
        teams = [
            TeamState(side: .home, name: "主队", colorName: "home"),
            TeamState(side: .away, name: "客队", colorName: "away")
        ]
        currentPeriodIndex = 0
        periodBaseRemaining = periods.first?.duration ?? 0
        totalBaseElapsed = 0
    }

    var currentPeriod: PeriodTemplate {
        periods[min(max(currentPeriodIndex, 0), max(periods.count - 1, 0))]
    }

    var currentPeriodDuration: TimeInterval {
        currentPeriod.duration
    }

    var remainingTime: TimeInterval {
        guard isRunning, !isPaused else { return max(0, periodBaseRemaining) }
        _ = tickDate
        guard let periodAnchorDate else { return max(0, periodBaseRemaining) }
        return max(0, periodBaseRemaining - Date().timeIntervalSince(periodAnchorDate))
    }

    var elapsedTime: TimeInterval {
        _ = tickDate
        return max(0, totalBaseElapsed + max(0, currentPeriodDuration - remainingTime))
    }

    var currentPeriodProgress: Double {
        guard currentPeriodDuration > 0 else { return 0 }
        return min(1, max(0, 1 - remainingTime / currentPeriodDuration))
    }

    var matchProgress: Double {
        guard !periods.isEmpty else { return 0 }
        return min(1, max(0, (Double(currentPeriodIndex) + currentPeriodProgress) / Double(periods.count)))
    }

    var isMatchStarted: Bool {
        startedAt != nil
    }

    var isMatchEnded: Bool {
        endedAt != nil
    }

    var canUseTimeout: Bool {
        maxTimeouts > 0
    }

    var canTrackFouls: Bool {
        maxFouls > 0
    }

    func team(for side: TeamSide) -> TeamState? {
        teams.first(where: { $0.side == side })
    }

    func start() {
        if isMatchEnded { reset() }
        if isPaused {
            resume()
            return
        }
        guard !isRunning else { return }
        startedAt = Date()
        endedAt = nil
        periodBaseRemaining = currentPeriodDuration
        isRunning = true
        isPaused = false
        periodAnchorDate = Date()
        tickDate = Date()
        scheduleTimer()
    }

    func pause() {
        guard isRunning, !isPaused else { return }
        if let periodAnchorDate {
            let delta = Date().timeIntervalSince(periodAnchorDate)
            periodBaseRemaining = max(0, periodBaseRemaining - delta)
        }
        isPaused = true
        stopTimer()
    }

    func resume() {
        guard isRunning, isPaused else { return }
        isPaused = false
        periodAnchorDate = Date()
        tickDate = Date()
        scheduleTimer()
    }

    func reset() {
        stopTimer()
        currentPeriodIndex = 0
        periodBaseRemaining = currentPeriodDuration
        totalBaseElapsed = 0
        startedAt = nil
        endedAt = nil
        isRunning = false
        isPaused = false
        tickDate = Date()
        teams = teams.map {
            TeamState(
                id: $0.id,
                side: $0.side,
                name: $0.name,
                colorName: $0.colorName,
                score: 0,
                fouls: 0,
                timeoutsUsed: 0
            )
        }
    }

    func nextPeriod() {
        settleCurrentPeriod()
        if currentPeriodIndex < periods.count - 1 {
            currentPeriodIndex += 1
            periodBaseRemaining = currentPeriodDuration
            if isRunning, !isPaused { periodAnchorDate = Date() }
            tickDate = Date()
        } else {
            finishMatch()
        }
    }

    func previousPeriod() {
        settleCurrentPeriod()
        guard currentPeriodIndex > 0 else { return }
        currentPeriodIndex -= 1
        periodBaseRemaining = currentPeriodDuration
        if isRunning, !isPaused { periodAnchorDate = Date() }
        tickDate = Date()
    }

    func goToPeriod(_ index: Int) {
        settleCurrentPeriod()
        currentPeriodIndex = min(max(index, 0), max(periods.count - 1, 0))
        periodBaseRemaining = currentPeriodDuration
        if isRunning, !isPaused { periodAnchorDate = Date() }
        tickDate = Date()
    }

    func setPeriodDuration(_ duration: TimeInterval) {
        let clamped = min(max(duration, 1), 24 * 60 * 60)
        periods[min(max(currentPeriodIndex, 0), max(periods.count - 1, 0))].duration = clamped
        periodBaseRemaining = clamped
        if isRunning, !isPaused { periodAnchorDate = Date() }
        tickDate = Date()
    }

    func finishMatch() {
        settleCurrentPeriod()
        isRunning = false
        isPaused = false
        endedAt = Date()
        stopTimer()
        onMatchFinish?()
    }

    func addScore(teamID: UUID, action: ScoreAction) {
        guard let index = teams.firstIndex(where: { $0.id == teamID }) else { return }
        let nextScore = teams[index].score + action.points
        teams[index].score = allowsNegativeScore ? nextScore : max(0, nextScore)
    }

    func addFoul(teamID: UUID) {
        guard maxFouls > 0, let index = teams.firstIndex(where: { $0.id == teamID }), teams[index].fouls < maxFouls else { return }
        teams[index].fouls += 1
    }

    func removeFoul(teamID: UUID) {
        guard let index = teams.firstIndex(where: { $0.id == teamID }) else { return }
        teams[index].fouls = max(0, teams[index].fouls - 1)
    }

    func useTimeout(teamID: UUID) {
        guard maxTimeouts > 0, let index = teams.firstIndex(where: { $0.id == teamID }), teams[index].timeoutsUsed < maxTimeouts else { return }
        teams[index].timeoutsUsed += 1
    }

    func restoreTimeout(teamID: UUID) {
        guard let index = teams.firstIndex(where: { $0.id == teamID }) else { return }
        teams[index].timeoutsUsed = max(0, teams[index].timeoutsUsed - 1)
    }

    func renameTeam(_ teamID: UUID, name: String) {
        guard let index = teams.firstIndex(where: { $0.id == teamID }) else { return }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        teams[index].name = trimmed.isEmpty ? (teams[index].side == .home ? "主队" : "客队") : trimmed
    }

    func setTeamColor(_ teamID: UUID, colorName: String) {
        guard let index = teams.firstIndex(where: { $0.id == teamID }) else { return }
        teams[index].colorName = colorName
    }

    private func scheduleTimer() {
        stopTimer()
        let nextTimer = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in
            self?.handleTick()
        }
        RunLoop.main.add(nextTimer, forMode: .common)
        timer = nextTimer
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
        periodAnchorDate = nil
    }

    private func handleTick() {
        tickDate = Date()
        guard isRunning, !isPaused else { return }
        if remainingTime <= 0 {
            settleCurrentPeriod()
            if currentPeriodIndex < periods.count - 1 {
                currentPeriodIndex += 1
                periodBaseRemaining = currentPeriodDuration
                periodAnchorDate = Date()
                tickDate = Date()
                onPeriodEnd?()
            } else {
                isRunning = false
                isPaused = false
                endedAt = Date()
                stopTimer()
                onMatchFinish?()
            }
        }
    }

    private func settleCurrentPeriod() {
        let elapsedInCurrentPeriod = max(0, currentPeriodDuration - remainingTime)
        totalBaseElapsed += elapsedInCurrentPeriod
        periodBaseRemaining = currentPeriodDuration
        periodAnchorDate = nil
        tickDate = Date()
    }
}
