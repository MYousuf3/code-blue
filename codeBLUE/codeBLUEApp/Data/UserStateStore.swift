import Foundation

enum UserStateStore {
    private static let fileName = "user_state.json"

    static func load() -> UserState {
        guard let url = storageURL() else { return .empty }
        guard let data = try? Data(contentsOf: url) else { return .empty }
        return (try? JSONDecoder().decode(UserState.self, from: data)) ?? .empty
    }

    static func save(_ state: UserState) {
        guard let url = storageURL() else { return }

        do {
            let data = try JSONEncoder().encode(state)
            try data.write(to: url, options: [.atomic])
        } catch {
            // Keep app usable even when persistence fails.
        }
    }

    private static func storageURL() -> URL? {
        guard let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }

        let folder = base.appendingPathComponent("codeBLUE", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent(fileName)
    }
}
