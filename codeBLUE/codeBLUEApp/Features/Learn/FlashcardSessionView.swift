import SwiftUI

struct FlashcardSessionView: View {
    @EnvironmentObject private var store: AppStore
    let filter: AppStore.StudyFilter

    @State private var index = 0
    @State private var revealAnswer = false
    @State private var isComplete = false

    private var cards: [Flashcard] {
        store.cards(for: filter)
    }

    private var currentCard: Flashcard? {
        guard cards.isEmpty == false else { return nil }
        return cards[min(index, cards.count - 1)]
    }

    var body: some View {
        VStack(spacing: 14) {
            if cards.isEmpty {
                GlassCard {
                    Text("No flashcards match this filter yet.")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            } else if isComplete {
                GlassCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Session Complete")
                            .font(.title3.bold())
                            .foregroundStyle(AppTheme.primary)
                        Text("You reviewed \(cards.count) cards. Hard cards are tracked in Weak Areas.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
            } else if let card = currentCard {
                GlassCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Card \(index + 1) of \(cards.count)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.secondary)

                        Text(revealAnswer ? "Answer" : "Question")
                            .font(.headline)
                            .foregroundStyle(AppTheme.primary)

                        Text(revealAnswer ? card.answer : card.question)
                            .font(.title3.weight(.semibold))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, minHeight: 220, alignment: .topLeading)
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        revealAnswer.toggle()
                    }
                } label: {
                    Text(revealAnswer ? "Show Question" : "Flip Card")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(AppTheme.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)

                HStack(spacing: 8) {
                    ForEach(CardDifficulty.allCases, id: \.self) { difficulty in
                        DifficultyButton(
                            difficulty: difficulty,
                            isSelected: store.cardDifficultyByID[card.id] == difficulty
                        ) {
                            store.markCardDifficulty(cardID: card.id, difficulty: difficulty, tags: card.tags)
                        }
                    }
                }

                HStack(spacing: 12) {
                    Button("Previous") {
                        index = max(0, index - 1)
                        revealAnswer = false
                    }
                    .buttonStyle(.bordered)
                    .tint(AppTheme.secondary)
                    .disabled(index == 0)

                    Spacer()

                    Button(index == cards.count - 1 ? "Finish" : "Next") {
                        if index < cards.count - 1 {
                            index += 1
                            revealAnswer = false
                        } else {
                            isComplete = true
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.primary)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(AppTheme.gradient.ignoresSafeArea())
        .navigationTitle("Flashcards")
        .navigationBarTitleDisplayMode(.inline)
    }
}
