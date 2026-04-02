import Foundation

enum SeedContentLoader {
    static func load() -> ContentBundle {
        guard let url = Bundle.main.url(forResource: "seed_content", withExtension: "json") else {
            return fallbackBundle
        }

        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(ContentBundle.self, from: data)
        } catch {
            return fallbackBundle
        }
    }

    private static var fallbackBundle: ContentBundle {
        ContentBundle(
            metadata: ContentMetadata(
                sourceName: "Georgia OEMS Sample",
                packageVersion: "2026.04.02",
                packageUpdatedAt: "2026-04-02"
            ),
            protocols: [],
            flashcards: [],
            quizQuestions: [],
            scenarios: []
        )
    }
}
