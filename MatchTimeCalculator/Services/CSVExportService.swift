import Foundation

struct CSVExportService {
    func exportURL(records: [MatchRecord]) -> URL? {
        var lines: [String] = [
            "开始时间,结束时间,比赛模板,主队,客队,主队得分,客队得分,完成局数,总局数,总时长,事件摘要"
        ]

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

        for record in records {
            let values = [
                formatter.string(from: record.startedAt),
                formatter.string(from: record.endedAt),
                record.templateName,
                record.homeTeamName,
                record.awayTeamName,
                String(record.homeTeamScore),
                String(record.awayTeamScore),
                String(record.completedPeriods),
                String(record.totalPeriods),
                record.durationText,
                record.eventSummary
            ].map(escape)
            lines.append(values.joined(separator: ","))
        }

        let url = FileManager.default.temporaryDirectory.appendingPathComponent("正计时计算器历史.csv")
        var data = Data([0xEF, 0xBB, 0xBF])
        data.append(lines.joined(separator: "\n").data(using: .utf8) ?? Data())
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    private func escape(_ value: String) -> String {
        let escaped = value.replacingOccurrences(of: "\"", with: "\"\"")
        return "\"\(escaped)\""
    }
}
