import Foundation

struct UserState: Codable {
    var favoriteProtocolIDs: Set<String>
    var recentProtocolIDs: [String]
    var cardDifficultyByID: [String: CardDifficulty]
    var missedQuestionIDs: Set<String>
    var missedTags: [String: Int]
    var disclaimerAccepted: Bool

    static let empty = UserState(
        favoriteProtocolIDs: [],
        recentProtocolIDs: [],
        cardDifficultyByID: [:],
        missedQuestionIDs: [],
        missedTags: [:],
        disclaimerAccepted: false
    )
}

struct QuizResult {
    let questionID: String
    let isCorrect: Bool
    let tags: [String]
}

struct ScenarioResult {
    let wasCorrect: Bool
    let tag: String
}
