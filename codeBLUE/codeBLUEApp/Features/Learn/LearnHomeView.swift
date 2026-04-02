import SwiftUI

struct LearnHomeView: View {
    @EnvironmentObject private var store: AppStore

    @State private var selectedCategory: String = "All"
    @State private var favoritesOnly = false
    @State private var missedOnly = false
    @State private var showDisclaimer = false

    private var filter: AppStore.StudyFilter {
        AppStore.StudyFilter(
            category: selectedCategory == "All" ? nil : selectedCategory,
            favoritesOnly: favoritesOnly,
            missedOnly: missedOnly
        )
    }

    private var cardSetCount: Int {
        store.cards(for: filter).count
    }

    private var quizSetCount: Int {
        store.quizzes(for: filter).count
    }

    private var scenarioSetCount: Int {
        store.scenarioCases(for: filter).count
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                filterPanel
                progressPanel
                weakAreaPanel

                NavigationLink {
                    FlashcardSessionView(filter: filter)
                } label: {
                    ModeCardView(
                        title: "Flashcards",
                        subtitle: "Flip cards and mark difficulty (\(cardSetCount) cards)",
                        icon: "rectangle.stack.fill.badge.person.crop"
                    )
                }
                .buttonStyle(.plain)

                NavigationLink {
                    QuizSessionView(filter: filter)
                } label: {
                    ModeCardView(
                        title: "Quiz Mode",
                        subtitle: "Multiple-choice review (\(quizSetCount) questions)",
                        icon: "checklist"
                    )
                }
                .buttonStyle(.plain)

                NavigationLink {
                    ScenarioSessionView(filter: filter)
                } label: {
                    ModeCardView(
                        title: "Scenario Mode",
                        subtitle: "Call-based decision drills (\(scenarioSetCount) scenarios)",
                        icon: "stethoscope"
                    )
                }
                .buttonStyle(.plain)
            }
            .padding(16)
        }
        .background(AppTheme.gradient.ignoresSafeArea())
        .navigationTitle("Learn")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showDisclaimer = true
                } label: {
                    Image(systemName: "info.circle")
                }
            }
        }
        .sheet(isPresented: $showDisclaimer) {
            DisclaimerView { showDisclaimer = false }
        }
    }

    private var filterPanel: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Study Filters")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primary)

                Menu {
                    Button("All") { selectedCategory = "All" }
                    ForEach(store.categories, id: \.self) { category in
                        Button(category) { selectedCategory = category }
                    }
                } label: {
                    HStack {
                        Text("Category: \(selectedCategory)")
                            .font(.subheadline)
                        Spacer()
                        Image(systemName: "chevron.down")
                    }
                    .padding(10)
                    .background(Color.white.opacity(0.9))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }

                Toggle("Favorites only", isOn: $favoritesOnly)
                Toggle("Missed items only", isOn: $missedOnly)
            }
        }
    }

    private var progressPanel: some View {
        let ratedCards = store.cardDifficultyByID.count
        let totalCards = max(store.flashcards.count, 1)
        let completion = Double(ratedCards) / Double(totalCards)
        let hardCards = store.cardDifficultyByID.values.filter { $0 == .hard }.count
        let confidence = 1 - (Double(hardCards) / Double(totalCards))

        return GlassCard {
            HStack(spacing: 24) {
                ProgressRingView(title: "Coverage", value: completion)
                ProgressRingView(title: "Confidence", value: max(confidence, 0.0))
            }
        }
    }

    private var weakAreaPanel: some View {
        let areas = store.weakAreas()

        return GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Weak Areas")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primary)

                if areas.isEmpty {
                    Text("No weak trends yet. Complete a quiz or scenario to generate insights.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(areas) { area in
                        HStack {
                            Text(area.tag)
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            Text("\(area.count)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }
}
