import SwiftUI

struct ScenarioSessionView: View {
    @EnvironmentObject private var store: AppStore
    let filter: AppStore.StudyFilter

    @State private var scenarioIndex = 0
    @State private var stageIndex = 0
    @State private var selectedOptionID: String?
    @State private var completedScenarioIDs: Set<String> = []

    private var filteredScenarios: [ScenarioCase] {
        store.scenarioCases(for: filter)
    }

    private var scenario: ScenarioCase? {
        guard filteredScenarios.isEmpty == false else { return nil }
        return filteredScenarios[min(scenarioIndex, filteredScenarios.count - 1)]
    }

    private var stage: ScenarioStage? {
        guard let scenario else { return nil }
        guard scenario.stages.indices.contains(stageIndex) else { return nil }
        return scenario.stages[stageIndex]
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                if let scenario, let stage {
                    scenarioView(scenario: scenario, stage: stage)
                } else {
                    GlassCard {
                        Text("No scenarios match this filter yet.")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(16)
        }
        .background(AppTheme.gradient.ignoresSafeArea())
        .navigationTitle("Scenario Mode")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func scenarioView(scenario: ScenarioCase, stage: ScenarioStage) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(scenario.title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.primary)
                Text("Scenario \(scenarioIndex + 1) of \(filteredScenarios.count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(scenario.dispatch)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }

        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text(stage.question)
                    .font(.headline)

                ForEach(stage.options) { option in
                    Button {
                        guard selectedOptionID == nil else { return }
                        selectedOptionID = option.id
                        let correct = option.id == stage.correctOptionID
                        store.recordScenarioResult(ScenarioResult(wasCorrect: correct, tag: option.tag))
                    } label: {
                        HStack {
                            Text(option.text)
                                .font(.subheadline)
                                .multilineTextAlignment(.leading)
                            Spacer()

                            if selectedOptionID == option.id {
                                Image(systemName: option.id == stage.correctOptionID ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundStyle(option.id == stage.correctOptionID ? Color.green : Color.red)
                            } else if selectedOptionID != nil, option.id == stage.correctOptionID {
                                Image(systemName: "checkmark.circle")
                                    .foregroundStyle(Color.green)
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(backgroundColor(option: option, correctOptionID: stage.correctOptionID))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedOptionID != nil)
                }

                if let selectedOptionID,
                   let selected = stage.options.first(where: { $0.id == selectedOptionID }) {
                    Text(selected.outcome)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Button(nextButtonLabel(for: scenario)) {
                        advance(scenario: scenario)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.primary)
                }
            }
        }

        if completedScenarioIDs.contains(scenario.id) {
            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Debrief")
                        .font(.headline)
                        .foregroundStyle(AppTheme.primary)
                    Text(scenario.debrief)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private func nextButtonLabel(for scenario: ScenarioCase) -> String {
        if stageIndex < scenario.stages.count - 1 { return "Next Stage" }
        if scenarioIndex < filteredScenarios.count - 1 { return "Next Scenario" }
        return "Restart Session"
    }

    private func advance(scenario: ScenarioCase) {
        if stageIndex < scenario.stages.count - 1 {
            stageIndex += 1
            selectedOptionID = nil
            return
        }

        completedScenarioIDs.insert(scenario.id)

        if scenarioIndex < filteredScenarios.count - 1 {
            scenarioIndex += 1
            stageIndex = 0
            selectedOptionID = nil
        } else {
            scenarioIndex = 0
            stageIndex = 0
            selectedOptionID = nil
            completedScenarioIDs.removeAll()
        }
    }

    private func backgroundColor(option: ScenarioOption, correctOptionID: String) -> Color {
        guard let selectedOptionID else {
            return AppTheme.surface
        }

        if option.id == correctOptionID {
            return Color.green.opacity(0.14)
        }

        if option.id == selectedOptionID {
            return Color.red.opacity(0.12)
        }

        return AppTheme.surface
    }
}
