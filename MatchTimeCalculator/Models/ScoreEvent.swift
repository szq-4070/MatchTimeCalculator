import Foundation
import SwiftData

@Model
final class ScoreEvent: Identifiable {
    @Attribute(.unique) var id: UUID
    var matchID: UUID
    var teamSideRaw: String
    var actionTitle: String
    var points: Int
    var periodIndex: Int
    var timestamp: Date

    init(
        id: UUID = UUID(),
        matchID: UUID,
        teamSide: TeamSide,
        actionTitle: String,
        points: Int,
        periodIndex: Int,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.matchID = matchID
        self.teamSideRaw = teamSide.rawValue
        self.actionTitle = actionTitle
        self.points = points
        self.periodIndex = periodIndex
        self.timestamp = timestamp
    }

    var teamSide: TeamSide {
        TeamSide(rawValue: teamSideRaw) ?? .home
    }
}
