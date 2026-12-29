import Foundation

struct ScoreAction: Identifiable, Hashable, Codable {
    var id: UUID
    var title: String
    var points: Int

    init(id: UUID = UUID(), title: String, points: Int) {
        self.id = id
        self.title = title
        self.points = points
    }
}

struct PeriodTemplate: Identifiable, Hashable, Codable {
    var id: UUID
    var title: String
    var duration: TimeInterval

    init(id: UUID = UUID(), title: String, duration: TimeInterval) {
        self.id = id
        self.title = title
        self.duration = duration
    }
}

struct MatchTemplate: Identifiable, Hashable, Codable {
    var id: UUID
    var name: String
    var periods: [PeriodTemplate]
    var scoreActions: [ScoreAction]
    var maxTimeouts: Int
    var maxFouls: Int
    var allowsNegativeScore: Bool

    init(
        id: UUID = UUID(),
        name: String,
        periods: [PeriodTemplate],
        scoreActions: [ScoreAction],
        maxTimeouts: Int,
        maxFouls: Int,
        allowsNegativeScore: Bool = false
    ) {
        self.id = id
        self.name = name
        self.periods = periods
        self.scoreActions = scoreActions
        self.maxTimeouts = maxTimeouts
        self.maxFouls = maxFouls
        self.allowsNegativeScore = allowsNegativeScore
    }

    var totalDuration: TimeInterval {
        periods.reduce(0) { $0 + $1.duration }
    }

    var periodSummary: String {
        guard let first = periods.first else { return "自定义" }
        if periods.count == 1 { return "1 段 · \(first.duration.shortFormatted)" }
        let sameDuration = periods.allSatisfy { abs($0.duration - first.duration) < 0.01 }
        return sameDuration
            ? "\(periods.count) 段 · 每段 \(first.duration.shortFormatted)"
            : "\(periods.count) 段 · 共 \(totalDuration.longFormatted)"
    }

    static let basketball = MatchTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000101")!,
        name: "篮球",
        periods: (1...4).map { PeriodTemplate(title: "第 \($0) 节", duration: 600) },
        scoreActions: [
            ScoreAction(title: "+1", points: 1),
            ScoreAction(title: "+2", points: 2),
            ScoreAction(title: "+3", points: 3),
            ScoreAction(title: "-1", points: -1)
        ],
        maxTimeouts: 5,
        maxFouls: 12
    )

    static let football = MatchTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000102")!,
        name: "足球",
        periods: [PeriodTemplate(title: "上半场", duration: 2700), PeriodTemplate(title: "下半场", duration: 2700)],
        scoreActions: [ScoreAction(title: "+1", points: 1)],
        maxTimeouts: 3,
        maxFouls: 12
    )

    static let futsal = MatchTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000103")!,
        name: "五人制足球",
        periods: [PeriodTemplate(title: "上半场", duration: 1200), PeriodTemplate(title: "下半场", duration: 1200)],
        scoreActions: [ScoreAction(title: "+1", points: 1)],
        maxTimeouts: 1,
        maxFouls: 10
    )

    static let volleyball = MatchTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000104")!,
        name: "排球",
        periods: (1...5).map { PeriodTemplate(title: "第 \($0) 局", duration: 1500) },
        scoreActions: [ScoreAction(title: "+1", points: 1), ScoreAction(title: "-1", points: -1)],
        maxTimeouts: 2,
        maxFouls: 0
    )

    static let debate = MatchTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000105")!,
        name: "辩论赛",
        periods: [
            PeriodTemplate(title: "立论", duration: 180),
            PeriodTemplate(title: "攻辩", duration: 300),
            PeriodTemplate(title: "自由辩论", duration: 480),
            PeriodTemplate(title: "总结陈词", duration: 180)
        ],
        scoreActions: [ScoreAction(title: "+1", points: 1), ScoreAction(title: "+2", points: 2), ScoreAction(title: "-1", points: -1)],
        maxTimeouts: 0,
        maxFouls: 0,
        allowsNegativeScore: true
    )

    static let training = MatchTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000106")!,
        name: "训练计时",
        periods: [PeriodTemplate(title: "训练", duration: 1800)],
        scoreActions: [ScoreAction(title: "+1", points: 1)],
        maxTimeouts: 0,
        maxFouls: 0
    )

    static let builtIn: [MatchTemplate] = [basketball, football, futsal, volleyball, debate, training]

    static func named(_ id: UUID) -> MatchTemplate {
        builtIn.first(where: { $0.id == id }) ?? basketball
    }
}

enum TeamSide: String, Codable, Hashable, CaseIterable, Identifiable {
    case home
    case away

    var id: String { rawValue }
}

struct TeamState: Identifiable, Hashable, Codable {
    var id: UUID
    var side: TeamSide
    var name: String
    var colorName: String
    var score: Int
    var fouls: Int
    var timeoutsUsed: Int

    init(
        id: UUID = UUID(),
        side: TeamSide,
        name: String,
        colorName: String,
        score: Int = 0,
        fouls: Int = 0,
        timeoutsUsed: Int = 0
    ) {
        self.id = id
        self.side = side
        self.name = name
        self.colorName = colorName
        self.score = score
        self.fouls = fouls
        self.timeoutsUsed = timeoutsUsed
    }
}
