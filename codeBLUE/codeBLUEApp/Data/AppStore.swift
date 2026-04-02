import Foundation
import Combine

@MainActor
final class AppStore: ObservableObject {
    enum ProtocolListFilter: String, CaseIterable {
        case all = "All"
        case favorites = "Favorites"
        case recents = "Recents"
    }

    struct StudyFilter: Hashable {
        var category: String?
        var favoritesOnly: Bool
        var missedOnly: Bool

        static let none = StudyFilter(category: nil, favoritesOnly: false, missedOnly: false)
    }

    @Published private(set) var metadata: ContentMetadata
    @Published private(set) var protocols: [EMSProtocol]
    @Published private(set) var flashcards: [Flashcard]
    @Published private(set) var quizQuestions: [QuizQuestion]
    @Published private(set) var scenarios: [ScenarioCase]

    @Published private(set) var favoriteProtocolIDs: Set<String>
    @Published private(set) var recentProtocolIDs: [String]
    @Published private(set) var cardDifficultyByID: [String: CardDifficulty]
    @Published private(set) var missedQuestionIDs: Set<String>
    @Published private(set) var missedTags: [String: Int]
    @Published var disclaimerAccepted: Bool

    init(bundle: ContentBundle = SeedContentLoader.load(), userState: UserState = UserStateStore.load()) {
        metadata = bundle.metadata
        protocols = bundle.protocols.sorted { $0.priorityRank < $1.priorityRank }
        flashcards = bundle.flashcards
        quizQuestions = bundle.quizQuestions
        scenarios = bundle.scenarios

        favoriteProtocolIDs = userState.favoriteProtocolIDs
        recentProtocolIDs = userState.recentProtocolIDs
        cardDifficultyByID = userState.cardDifficultyByID
        missedQuestionIDs = userState.missedQuestionIDs
        missedTags = userState.missedTags
        disclaimerAccepted = userState.disclaimerAccepted
    }

    var categories: [String] {
        let set = Set(protocols.map(\.category))
        return set.sorted()
    }

    func protocolsForList(query: String, filter: ProtocolListFilter) -> [EMSProtocol] {
        let base = ProtocolSearchEngine.search(protocols, query: query)

        switch filter {
        case .all:
            return base
        case .favorites:
            return base.filter { favoriteProtocolIDs.contains($0.id) }
        case .recents:
            let lookup = Dictionary(uniqueKeysWithValues: base.map { ($0.id, $0) })
            return recentProtocolIDs.compactMap { lookup[$0] }
        }
    }

    func protocolByID(_ id: String) -> EMSProtocol? {
        protocols.first { $0.id == id }
    }

    func toggleFavorite(protocolID: String) {
        if favoriteProtocolIDs.contains(protocolID) {
            favoriteProtocolIDs.remove(protocolID)
        } else {
            favoriteProtocolIDs.insert(protocolID)
        }
        persist()
    }

    func isFavorite(protocolID: String) -> Bool {
        favoriteProtocolIDs.contains(protocolID)
    }

    func markRecent(protocolID: String) {
        recentProtocolIDs.removeAll { $0 == protocolID }
        recentProtocolIDs.insert(protocolID, at: 0)
        recentProtocolIDs = Array(recentProtocolIDs.prefix(25))
        persist()
    }

    func cards(for filter: StudyFilter) -> [Flashcard] {
        let protocolIDs = filteredProtocolIDs(for: filter)
        return flashcards.filter { protocolIDs.contains($0.protocolID) }
    }

    func quizzes(for filter: StudyFilter) -> [QuizQuestion] {
        let protocolIDs = filteredProtocolIDs(for: filter)
        let questions = quizQuestions.filter { protocolIDs.contains($0.protocolID) }

        guard filter.missedOnly else { return questions }
        return questions.filter { missedQuestionIDs.contains($0.id) }
    }

    func scenarioCases(for filter: StudyFilter) -> [ScenarioCase] {
        let protocolIDs = filteredProtocolIDs(for: filter)
        return scenarios.filter { protocolIDs.contains($0.protocolID) }
    }

    func markCardDifficulty(cardID: String, difficulty: CardDifficulty, tags: [String]) {
        cardDifficultyByID[cardID] = difficulty
        if difficulty == .hard {
            tags.forEach { missedTags[$0, default: 0] += 1 }
        }
        persist()
    }

    func recordQuizResult(_ result: QuizResult) {
        if result.isCorrect {
            missedQuestionIDs.remove(result.questionID)
        } else {
            missedQuestionIDs.insert(result.questionID)
            result.tags.forEach { missedTags[$0, default: 0] += 1 }
        }
        persist()
    }

    func recordScenarioResult(_ result: ScenarioResult) {
        guard result.wasCorrect == false else {
            persist()
            return
        }
        missedTags[result.tag, default: 0] += 1
        persist()
    }

    func weakAreas(limit: Int = 6) -> [WeakArea] {
        missedTags
            .map { WeakArea(tag: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
            .prefix(limit)
            .map { $0 }
    }

    func setDisclaimerAccepted() {
        disclaimerAccepted = true
        persist()
    }

    private func filteredProtocolIDs(for filter: StudyFilter) -> Set<String> {
        var filtered = protocols

        if let category = filter.category, category.isEmpty == false {
            filtered = filtered.filter { $0.category == category }
        }

        if filter.favoritesOnly {
            filtered = filtered.filter { favoriteProtocolIDs.contains($0.id) }
        }

        let ids = Set(filtered.map(\.id))

        guard filter.missedOnly else { return ids }

        let missedProtocolIDsFromQuestions = Set(
            quizQuestions
                .filter { missedQuestionIDs.contains($0.id) }
                .map(\.protocolID)
        )
        let hardCardProtocolIDs = Set(
            flashcards
                .filter { cardDifficultyByID[$0.id] == .hard }
                .map(\.protocolID)
        )
        return ids.intersection(missedProtocolIDsFromQuestions.union(hardCardProtocolIDs))
    }

    private func persist() {
        let state = UserState(
            favoriteProtocolIDs: favoriteProtocolIDs,
            recentProtocolIDs: recentProtocolIDs,
            cardDifficultyByID: cardDifficultyByID,
            missedQuestionIDs: missedQuestionIDs,
            missedTags: missedTags,
            disclaimerAccepted: disclaimerAccepted
        )
        UserStateStore.save(state)
    }
}
