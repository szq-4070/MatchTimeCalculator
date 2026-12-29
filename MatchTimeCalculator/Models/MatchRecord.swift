import Foundation
import SwiftData

@Model
final class MatchRecord: Identifiable {
    @Attribute(.unique) var id: UUID
    var templateName: String
    var startedAt: Date
    var endedAt: Date
    var totalDuration: TimeInterval
    var homeTeamName: String
    var awayTeamName: String
    var homeTeamScore: Int
    var awayTeamScore: Int
    var completedPeriods: Int
    var totalPeriods: Int
    var eventSummary: String

    init(
        id: UUID = UUID(),
        templateName: String,
        startedAt: Date,
        endedAt: Date,
        totalDuration: TimeInterval,
        homeTeamName: String,
        awayTeamName: String,
        homeTeamScore: Int,
        awayTeamScore: Int,
        completedPeriods: Int,
        totalPeriods: Int,
        eventSummary: String
    ) {
        self.id = id
        self.templateName = templateName
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.totalDuration = totalDuration
        self.homeTeamName = homeTeamName
        self.awayTeamName = awayTeamName
        self.homeTeamScore = homeTeamScore
        self.awayTeamScore = awayTeamScore
        self.completedPeriods = completedPeriods
        self.totalPeriods = totalPeriods
        self.eventSummary = eventSummary
    }

    var durationText: String {
        totalDuration.longFormatted
    }
}

extension TimeInterval {
    var shortFormatted: String {
        let total = max(0, Int((self + 0.5) / 60))
        if total < 60 { return "\(total) 分钟" }
        let hours = total / 60
        let minutes = total % 60
        return minutes == 0 ? "\(hours) 小时" : "\(hours) 小时 \(minutes) 分钟"
    }

    var longFormatted: String {
        let total = max(0, Int((self + 0.5) / 60))
        let hours = total / 60
        let minutes = total % 60
        if hours == 0 { return "\(minutes) 分钟" }
        return minutes == 0 ? "\(hours) 小时" : "\(hours) 小时 \(minutes) 分钟"
    }

    var clockText: String {
        let value = max(0, Int(ceil(self)))
        let hours = value / 3600
        let minutes = (value % 3600) / 60
        let seconds = value % 60
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
