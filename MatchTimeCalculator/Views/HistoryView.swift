import SwiftData
import SwiftUI

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.themePalette) private var palette

    @Query(sort: \MatchRecord.startedAt, order: .reverse) private var records: [MatchRecord]

    @State private var showClearConfirmation = false
    @State private var shareURL: URL?
    @State private var isSharing = false

    var body: some View {
        NavigationStack {
            Group {
                if records.isEmpty {
                    ContentUnavailableView(
                        "暂无历史记录",
                        systemImage: "clock.arrow.circlepath",
                        description: Text("结束一场比赛后会自动保存到这里")
                    )
                    .background(palette.background)
                } else {
                    List {
                        ForEach(records) { record in
                            HistoryRecordRow(record: record)
                                .listRowBackground(palette.card)
                                .listRowSeparatorTint(palette.separator)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        delete(record)
                                    } label: {
                                        Label("删除", systemImage: "trash")
                                    }
                                }
                        }
                        .onDelete(perform: deleteRecords)
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                    .background(palette.background)
                }
            }
            .navigationTitle("历史记录")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            exportRecords()
                        } label: {
                            Label("导出 CSV", systemImage: "square.and.arrow.up")
                        }
                        .disabled(records.isEmpty)

                        Button(role: .destructive) {
                            showClearConfirmation = true
                        } label: {
                            Label("清空历史", systemImage: "trash")
                        }
                        .disabled(records.isEmpty)
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .confirmationDialog("清空全部历史记录？", isPresented: $showClearConfirmation, titleVisibility: .visible) {
                Button("全部清空", role: .destructive) {
                    clearRecords()
                }
                Button("取消", role: .cancel) {}
            }
            .sheet(isPresented: $isSharing, onDismiss: { shareURL = nil }) {
                if let shareURL {
                    ShareSheet(activityItems: [shareURL])
                }
            }
            .background(palette.background.ignoresSafeArea())
        }
    }

    private func delete(_ record: MatchRecord) {
        modelContext.delete(record)
        try? modelContext.save()
    }

    private func deleteRecords(at offsets: IndexSet) {
        for index in offsets where records.indices.contains(index) {
            modelContext.delete(records[index])
        }
        try? modelContext.save()
    }

    private func clearRecords() {
        for record in records {
            modelContext.delete(record)
        }
        try? modelContext.save()
    }

    private func exportRecords() {
        shareURL = CSVExportService().exportURL(records: records)
        isSharing = shareURL != nil
    }
}

private struct HistoryRecordRow: View {
    @Environment(\.themePalette) private var palette
    let record: MatchRecord

    private var dateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 HH:mm"
        return formatter.string(from: record.startedAt)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(record.templateName)
                        .font(.headline)
                    Text(dateText)
                        .font(.caption)
                        .foregroundStyle(palette.secondaryLabel)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Text("\(record.homeTeamScore) : \(record.awayTeamScore)")
                    .font(.title3.bold().monospacedDigit())
                    .foregroundStyle(palette.accent)
            }

            HStack(spacing: 8) {
                Label(record.homeTeamName, systemImage: "shield.lefthalf.filled")
                Text("vs")
                    .font(.caption)
                    .foregroundStyle(palette.secondaryLabel)
                Label(record.awayTeamName, systemImage: "shield.righthalf.filled")
            }
            .font(.subheadline)
            .foregroundStyle(palette.secondaryLabel)

            HStack(spacing: 12) {
                Label("\(record.completedPeriods)/\(record.totalPeriods) 段", systemImage: "sportscourt")
                Label(record.durationText, systemImage: "timer")
            }
            .font(.caption)
            .foregroundStyle(palette.secondaryLabel)

            if !record.eventSummary.isEmpty {
                Text(record.eventSummary)
                    .font(.caption)
                    .foregroundStyle(palette.secondaryLabel)
                    .lineLimit(3)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(record.templateName)，\(record.homeTeamName) \(record.homeTeamScore) 比 \(record.awayTeamScore) \(record.awayTeamName)")
    }
}
