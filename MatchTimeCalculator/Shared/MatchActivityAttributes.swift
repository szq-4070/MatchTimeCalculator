import ActivityKit
import Foundation

struct MatchActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var homeName: String
        var awayName: String
        var homeScore: Int
        var awayScore: Int
        var periodName: String
        var periodIndex: Int
        var totalPeriods: Int
        var remainingTime: TimeInterval
        var endDate: Date
        var isPaused: Bool
        var isFinished: Bool

        init(
            homeName: String,
            awayName: String,
            homeScore: Int,
            awayScore: Int,
            periodName: String,
            periodIndex: Int,
            totalPeriods: Int,
            remainingTime: TimeInterval,
            endDate: Date,
            isPaused: Bool,
            isFinished: Bool
        ) {
            self.homeName = homeName
            self.awayName = awayName
            self.homeScore = homeScore
            self.awayScore = awayScore
            self.periodName = periodName
            self.periodIndex = periodIndex
            self.totalPeriods = totalPeriods
            self.remainingTime = remainingTime
            self.endDate = endDate
            self.isPaused = isPaused
            self.isFinished = isFinished
        }
    }

    var matchID: String
}
