import Foundation

struct ContentBundle: Codable {
    let metadata: ContentMetadata
    let protocols: [EMSProtocol]
    let flashcards: [Flashcard]
    let quizQuestions: [QuizQuestion]
    let scenarios: [ScenarioCase]
}

struct ContentMetadata: Codable, Hashable {
    let sourceName: String
    let packageVersion: String
    let packageUpdatedAt: String
}

struct EMSProtocol: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let aliases: [String]
    let category: String
    let priorityRank: Int
    let overview: String
    let indications: [String]
    let signsSymptoms: [String]
    let assessment: [String]
    let immediateActions: [String]
    let treatmentSteps: [String]
    let contraindications: [String]
    let adultNotes: [String]
    let pediatricNotes: [String]
    let medications: [ProtocolMedication]
    let transportNotes: [String]
    let source: String
    let reviewDate: String
    let lastUpdated: String

    var searchableTerms: [String] {
        [title, category] + aliases
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case aliases
        case category
        case priorityRank
        case overview
        case indications
        case signsSymptoms
        case assessment
        case immediateActions
        case treatmentSteps
        case contraindications
        case adultNotes
        case pediatricNotes
        case medications
        case transportNotes
        case source
        case reviewDate
        case lastUpdated
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        aliases = try container.decode([String].self, forKey: .aliases)
        category = try container.decode(String.self, forKey: .category)
        priorityRank = try container.decode(Int.self, forKey: .priorityRank)
        overview = try container.decode(String.self, forKey: .overview)
        signsSymptoms = try container.decode([String].self, forKey: .signsSymptoms)
        indications = try container.decodeIfPresent([String].self, forKey: .indications) ?? signsSymptoms
        assessment = try container.decode([String].self, forKey: .assessment)
        immediateActions = try container.decode([String].self, forKey: .immediateActions)
        treatmentSteps = try container.decode([String].self, forKey: .treatmentSteps)
        contraindications = try container.decode([String].self, forKey: .contraindications)
        adultNotes = try container.decode([String].self, forKey: .adultNotes)
        pediatricNotes = try container.decode([String].self, forKey: .pediatricNotes)
        medications = try container.decode([ProtocolMedication].self, forKey: .medications)
        transportNotes = try container.decode([String].self, forKey: .transportNotes)
        source = try container.decode(String.self, forKey: .source)
        reviewDate = try container.decode(String.self, forKey: .reviewDate)
        lastUpdated = try container.decode(String.self, forKey: .lastUpdated)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(aliases, forKey: .aliases)
        try container.encode(category, forKey: .category)
        try container.encode(priorityRank, forKey: .priorityRank)
        try container.encode(overview, forKey: .overview)
        try container.encode(indications, forKey: .indications)
        try container.encode(signsSymptoms, forKey: .signsSymptoms)
        try container.encode(assessment, forKey: .assessment)
        try container.encode(immediateActions, forKey: .immediateActions)
        try container.encode(treatmentSteps, forKey: .treatmentSteps)
        try container.encode(contraindications, forKey: .contraindications)
        try container.encode(adultNotes, forKey: .adultNotes)
        try container.encode(pediatricNotes, forKey: .pediatricNotes)
        try container.encode(medications, forKey: .medications)
        try container.encode(transportNotes, forKey: .transportNotes)
        try container.encode(source, forKey: .source)
        try container.encode(reviewDate, forKey: .reviewDate)
        try container.encode(lastUpdated, forKey: .lastUpdated)
    }
}

struct ProtocolMedication: Codable, Hashable {
    let name: String
    let dose: String
    let route: String
    let notes: String
}

struct Flashcard: Codable, Identifiable, Hashable {
    let id: String
    let protocolID: String
    let question: String
    let answer: String
    let tags: [String]
}

struct QuizQuestion: Codable, Identifiable, Hashable {
    let id: String
    let protocolID: String
    let prompt: String
    let options: [String]
    let correctIndex: Int
    let rationale: String
    let tags: [String]
}

struct ScenarioCase: Codable, Identifiable, Hashable {
    let id: String
    let protocolID: String
    let title: String
    let category: String
    let dispatch: String
    let stages: [ScenarioStage]
    let debrief: String
    let tags: [String]
}

struct ScenarioStage: Codable, Identifiable, Hashable {
    let id: String
    let question: String
    let options: [ScenarioOption]
    let correctOptionID: String
}

struct ScenarioOption: Codable, Identifiable, Hashable {
    let id: String
    let text: String
    let outcome: String
    let tag: String
}

enum CardDifficulty: String, Codable, CaseIterable {
    case easy
    case medium
    case hard
}

struct WeakArea: Identifiable, Hashable {
    let tag: String
    let count: Int

    var id: String { tag }
}
