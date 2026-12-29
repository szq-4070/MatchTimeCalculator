import SwiftUI

struct TemplatePickerView: View {
    @Environment(MatchViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.themePalette) private var palette

    @State private var customName = "自定义比赛"
    @State private var periodCount = 4
    @State private var periodMinutes = 10
    @State private var selectedPoints: Set<Int> = [1, 2, 3]
    @State private var maxTimeouts = 5
    @State private var maxFouls = 12

    var body: some View {
        NavigationStack {
            Form {
                Section("内置模板") {
                    ForEach(MatchTemplate.builtIn) { template in
                        Button {
                            viewModel.applyTemplate(template)
                            dismiss()
                        } label: {
                            TemplateRow(template: template, isSelected: template.id == viewModel.selectedTemplateID)
                        }
                        .foregroundStyle(palette.label)
                    }
                }

                Section("自定义模板") {
                    TextField("模板名称", text: $customName)
                        .submitLabel(.done)

                    Stepper("段数：\(periodCount)", value: $periodCount, in: 1...12)

                    HStack {
                        Text("每段时长")
                        Spacer()
                        Text("\(periodMinutes) 分钟")
                            .foregroundStyle(.secondary)
                    }
                    Stepper("每段分钟数", value: $periodMinutes, in: 1...120)
                        .labelsHidden()

                    VStack(alignment: .leading, spacing: 8) {
                        Text("计分动作")
                            .font(.headline)
                        HStack(spacing: 10) {
                            pointToggle(title: "+1", value: 1)
                            pointToggle(title: "+2", value: 2)
                            pointToggle(title: "+3", value: 3)
                            pointToggle(title: "-1", value: -1)
                        }
                    }
                    .padding(.vertical, 4)

                    Stepper("暂停次数：\(maxTimeouts)", value: $maxTimeouts, in: 0...10)
                    Stepper("犯规上限：\(maxFouls)", value: $maxFouls, in: 0...30)

                    Button {
                        viewModel.applyTemplate(makeCustomTemplate())
                        dismiss()
                    } label: {
                        Text("使用自定义模板")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(customName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .scrollContentBackground(.hidden)
            .background(palette.background)
            .navigationTitle("比赛模板")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }

    private func pointToggle(title: String, value: Int) -> some View {
        let isOn = selectedPoints.contains(value)
        return Button {
            if isOn, value != 1 {
                selectedPoints.remove(value)
            } else {
                selectedPoints.insert(value)
            }
        } label: {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(isOn ? palette.accent : palette.cardSecondary, in: RoundedRectangle(cornerRadius: 14))
                .foregroundStyle(isOn ? .white : palette.label)
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func makeCustomTemplate() -> MatchTemplate {
        let orderedActions = [1, 2, 3, -1]
            .filter { selectedPoints.contains($0) }
            .map { ScoreAction(title: $0 > 0 ? "+\($0)" : "\($0)", points: $0) }

        return MatchTemplate(
            name: customName.trimmingCharacters(in: .whitespacesAndNewlines),
            periods: (1...periodCount).map { PeriodTemplate(title: "第 \($0) 段", duration: TimeInterval(periodMinutes * 60)) },
            scoreActions: orderedActions.isEmpty ? [ScoreAction(title: "+1", points: 1)] : orderedActions,
            maxTimeouts: maxTimeouts,
            maxFouls: maxFouls
        )
    }
}

private struct TemplateRow: View {
    @Environment(\.themePalette) private var palette
    let template: MatchTemplate
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(template.name)
                    .font(.headline)
                Text(template.periodSummary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(palette.accent)
            }
        }
        .contentShape(Rectangle())
    }
}
