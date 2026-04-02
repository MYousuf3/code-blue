import SwiftUI

struct QuizSessionView: View {
    @EnvironmentObject private var store: AppStore
    let filter: AppStore.StudyFilter

    @State private var index = 0
    @State private var selectedIndex: Int?
    @State private var correctCount = 0
    @State private var isComplete = false

    private var questions: [QuizQuestion] {
        store.quizzes(for: filter)
    }

    private var currentQuestion: QuizQuestion? {
        guard questions.isEmpty == false else { return nil }
        return questions[min(index, questions.count - 1)]
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                if questions.isEmpty {
                    GlassCard {
                        Text("No quiz questions match this filter yet.")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                } else if isComplete {
                    completionView
                } else if let question = currentQuestion {
                    questionView(question)
                }
            }
            .padding(16)
        }
        .background(AppTheme.gradient.ignoresSafeArea())
        .navigationTitle("Quiz")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func questionView(_ question: QuizQuestion) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Question \(index + 1) of \(questions.count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.secondary)
                Text(question.prompt)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)

                ForEach(Array(question.options.enumerated()), id: \.offset) { optIndex, option in
                    Button {
                        guard selectedIndex == nil else { return }
                        selectedIndex = optIndex

                        let isCorrect = optIndex == question.correctIndex
                        if isCorrect { correctCount += 1 }
                        store.recordQuizResult(
                            QuizResult(questionID: question.id, isCorrect: isCorrect, tags: question.tags)
                        )
                    } label: {
                        HStack {
                            Text(option)
                                .font(.subheadline)
                                .multilineTextAlignment(.leading)
                            Spacer()
                            if selectedIndex != nil {
                                iconForOption(
                                    optionIndex: optIndex,
                                    correctIndex: question.correctIndex,
                                    selectedIndex: selectedIndex
                                )
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(backgroundColorForOption(optionIndex: optIndex, correctIndex: question.correctIndex))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedIndex != nil)
                }

                if selectedIndex != nil {
                    Text(question.rationale)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Button(index == questions.count - 1 ? "See Results" : "Next Question") {
                        if index == questions.count - 1 {
                            isComplete = true
                        } else {
                            index += 1
                            selectedIndex = nil
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.primary)
                }
            }
        }
    }

    private var completionView: some View {
        let score = Double(correctCount) / Double(max(questions.count, 1))

        return GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Session Complete")
                    .font(.title3.bold())
                    .foregroundStyle(AppTheme.primary)

                Text("Score: \(correctCount)/\(questions.count) (\(Int(score * 100))%)")
                    .font(.headline)

                Text("Missed questions are added to your weak-area tracking and can be reviewed with the Missed filter.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private func iconForOption(optionIndex: Int, correctIndex: Int, selectedIndex: Int?) -> some View {
        if optionIndex == correctIndex {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Color.green)
        } else if optionIndex == selectedIndex {
            Image(systemName: "xmark.circle.fill")
                .foregroundStyle(Color.red)
        }
    }

    private func backgroundColorForOption(optionIndex: Int, correctIndex: Int) -> Color {
        guard let selectedIndex else {
            return AppTheme.surface
        }

        if optionIndex == correctIndex {
            return Color.green.opacity(0.14)
        }

        if optionIndex == selectedIndex {
            return Color.red.opacity(0.12)
        }

        return AppTheme.surface
    }
}
