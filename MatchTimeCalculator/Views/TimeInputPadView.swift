import SwiftUI

struct TimeInputPadView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.themePalette) private var palette

    let initialSeconds: Int
    let title: String
    let onConfirm: (Int) -> Void

    @State private var selectedField: InputField = .minutes
    @State private var minutes: Int
    @State private var seconds: Int

    init(initialSeconds: Int, title: String, onConfirm: @escaping (Int) -> Void) {
        let value = max(0, initialSeconds)
        self.initialSeconds = value
        self.title = title
        self.onConfirm = onConfirm
        _minutes = State(initialValue: min(999, value / 60))
        _seconds = State(initialValue: min(59, value % 60))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                inputDisplay

                HStack(spacing: 14) {
                    fieldButton(.minutes, title: "分钟", value: minutes)
                    fieldButton(.seconds, title: "秒", value: seconds)
                }

                numberPad

                Button {
                    onConfirm(totalSeconds)
                    dismiss()
                } label: {
                    Text("确认时长")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle(color: palette.accent))
                .disabled(totalSeconds == 0)
            }
            .padding(20)
            .background(palette.background.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }

    private var inputDisplay: some View {
        HStack(alignment: .center, spacing: 10) {
            timeValue(String(format: "%03d", minutes), isActive: selectedField == .minutes)
            Text(":")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundStyle(palette.secondaryLabel)
            timeValue(String(format: "%02d", seconds), isActive: selectedField == .seconds)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(palette.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func timeValue(_ text: String, isActive: Bool) -> some View {
        Text(text)
            .font(.system(size: 54, weight: .bold, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(isActive ? palette.accent : palette.label)
            .padding(.horizontal, 14)
            .padding(.vertical, 4)
            .background(isActive ? palette.accent.opacity(0.12) : Color.clear, in: RoundedRectangle(cornerRadius: 16))
    }

    private func fieldButton(_ field: InputField, title: String, value: Int) -> some View {
        Button {
            selectedField = field
        } label: {
            VStack(spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(selectedField == field ? Color.white.opacity(0.82) : palette.secondaryLabel)
                Text(field == .minutes ? String(format: "%03d", value) : String(format: "%02d", value))
                    .font(.title2.bold().monospacedDigit())
                    .foregroundStyle(selectedField == field ? .white : palette.label)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(selectedField == field ? palette.accent : palette.card, in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var numberPad: some View {
        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(1...9, id: \.self) { digit in
                padButton(title: "\(digit)") { appendDigit(digit) }
            }
            padButton(title: "清除") {
                if selectedField == .minutes { minutes = 0 } else { seconds = 0 }
            }
            padButton(title: "0") { appendDigit(0) }
            padButton(title: "删除") {
                if selectedField == .minutes { minutes = max(0, minutes / 10) } else { seconds = max(0, seconds / 10) }
            }
        }
    }

    private func padButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.title3.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 58)
                .background(palette.card, in: RoundedRectangle(cornerRadius: 18))
                .foregroundStyle(palette.label)
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel(title == "删除" ? "删除一位数字" : title)
    }

    private var totalSeconds: Int {
        minutes * 60 + seconds
    }

    private func appendDigit(_ digit: Int) {
        if selectedField == .minutes {
            minutes = min(999, minutes * 10 + digit)
        } else {
            seconds = min(59, seconds * 10 + digit)
        }
    }
}

private enum InputField {
    case minutes
    case seconds
}
