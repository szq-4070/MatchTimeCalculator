import SwiftUI

struct ScoreboardView: View {
    @Environment(MatchViewModel.self) private var viewModel

    var body: some View {
        CardView {
            VStack(spacing: 16) {
                SectionHeaderView(title: "比分", subtitle: "点击动作计分，长按节奏由触觉反馈确认")

                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 14) {
                        ForEach(viewModel.controller.teams) { team in
                            TeamCardView(team: team)
                        }
                    }
                    VStack(spacing: 14) {
                        ForEach(viewModel.controller.teams) { team in
                            TeamCardView(team: team)
                        }
                    }
                }
            }
        }
    }
}

private struct TeamCardView: View {
    @Environment(MatchViewModel.self) private var viewModel
    @Environment(\.themePalette) private var palette

    let team: TeamState
    @State private var draftName: String

    init(team: TeamState) {
        self.team = team
        _draftName = State(initialValue: team.name)
    }

    var body: some View {
        VStack(spacing: 14) {
            teamHeader
            scoreRow
            actionGrid
            statsRow
            colorPickerRow
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(palette.cardSecondary.opacity(0.75), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(teamColor.opacity(0.24), lineWidth: 1)
        )
        .onChange(of: team.name) { _, newValue in
            draftName = newValue
        }
    }

    private var teamColor: Color {
        TeamColorChoice.color(for: team.colorName, palette: palette)
    }

    private var teamHeader: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(teamColor)
                .frame(width: 12, height: 12)
                .shadow(color: teamColor.opacity(0.45), radius: 4, y: 2)

            TextField("队伍名称", text: $draftName)
                .font(.headline)
                .textFieldStyle(.plain)
                .submitLabel(.done)
                .onSubmit {
                    viewModel.renameTeam(team.id, name: draftName)
                }

            Text(team.side == .home ? "主" : "客")
                .font(.caption.bold())
                .foregroundStyle(palette.secondaryLabel)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(palette.card, in: Capsule())
        }
    }

    private var scoreRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("\(team.score)")
                .font(.system(size: 58, weight: .bold, design: .rounded))
                .foregroundStyle(teamColor)
                .contentTransition(.numericText())
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(team.name)当前得分 \(team.score) 分")
    }

    private var actionGrid: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 66), spacing: 10)],
            spacing: 10
        ) {
            ForEach(viewModel.controller.scoreActions) { action in
                Button {
                    viewModel.addScore(teamID: team.id, action: action)
                } label: {
                    Text(action.title)
                }
                .buttonStyle(ScoreButtonStyle(color: teamColor))
                .disabled(
                    action.points < 0 &&
                    !viewModel.controller.allowsNegativeScore &&
                    team.score == 0
                )
                .accessibilityLabel("\(team.name) \(action.title)")
            }
        }
    }

    @ViewBuilder
    private var statsRow: some View {
        HStack(spacing: 10) {
            if viewModel.controller.canTrackFouls {
                StatControl(
                    title: "犯规",
                    value: team.fouls,
                    color: palette.warning,
                    minus: { viewModel.removeFoul(teamID: team.id) },
                    plus: { viewModel.addFoul(teamID: team.id) }
                )
            }

            if viewModel.controller.canUseTimeout {
                StatControl(
                    title: "暂停",
                    value: team.timeoutsUsed,
                    limit: viewModel.controller.maxTimeouts,
                    color: palette.accentSecondary,
                    minus: { viewModel.restoreTimeout(teamID: team.id) },
                    plus: { viewModel.useTimeout(teamID: team.id) }
                )
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var colorPickerRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TeamColorChoice.allCases) { choice in
                    let color = choice.color(using: palette)
                    Button {
                        viewModel.setTeamColor(team.id, colorName: choice.rawValue)
                    } label: {
                        Circle()
                            .fill(color)
                            .frame(width: 22, height: 22)
                            .overlay(
                                Circle()
                                    .stroke(palette.label, lineWidth: team.colorName == choice.rawValue ? 2 : 0)
                                    .padding(-3)
                            )
                    }
                    .buttonStyle(PressableButtonStyle())
                    .accessibilityLabel("\(team.name)队伍颜色：\(choice.title)")
                }
            }
            .padding(.horizontal, 2)
        }
    }
}

private struct StatControl: View {
    @Environment(\.themePalette) private var palette

    let title: String
    let value: Int
    var limit: Int? = nil
    let color: Color
    let minus: () -> Void
    let plus: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button(action: minus) {
                Image(systemName: "minus")
                    .font(.headline)
                    .frame(width: 30, height: 30)
                    .background(color.opacity(0.12), in: Circle())
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(value <= 0)

            VStack(spacing: 1) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(palette.secondaryLabel)
                Text(limit == nil ? "\(value)" : "\(value)/\(limit ?? 0)")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(color)
            }
            .frame(minWidth: 48)

            Button(action: plus) {
                Image(systemName: "plus")
                    .font(.headline)
                    .frame(width: 30, height: 30)
                    .background(color.opacity(0.12), in: Circle())
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(limit.map { value >= $0 } ?? false)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
        .background(palette.card.opacity(0.72), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
