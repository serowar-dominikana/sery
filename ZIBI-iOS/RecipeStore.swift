import Foundation
import Observation

@MainActor
@Observable
final class RecipeStore {
    private(set) var recipes: [Recipe] = []
    private(set) var persistenceError: String?

    private let fileName = "zibi-recipes.json"

    init() {
        load()
    }

    func add(_ recipe: Recipe) {
        recipes.append(recipe)
        save()
    }

    func update(_ recipe: Recipe) {
        guard let index = recipes.firstIndex(where: { $0.id == recipe.id }) else { return }
        var changed = recipe
        changed.updatedAt = .now
        recipes[index] = changed
        save()
    }

    func delete(_ recipe: Recipe) {
        recipes.removeAll { $0.id == recipe.id }
        save()
    }

    func clearPersistenceError() {
        persistenceError = nil
    }

    private var fileURL: URL? {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
            .first?
            .appendingPathComponent(fileName)
    }

    private func load() {
        guard let url = fileURL, FileManager.default.fileExists(atPath: url.path) else {
            recipes = []
            return
        }

        do {
            let data = try Data(contentsOf: url)
            recipes = try JSONDecoder.zibi.decode([Recipe].self, from: data)
            persistenceError = nil
        } catch {
            persistenceError = "Nie udało się odczytać lokalnej bazy receptur: \(error.localizedDescription)"
        }
    }

    private func save() {
        guard let url = fileURL else {
            persistenceError = "Nie można uzyskać dostępu do katalogu danych aplikacji."
            return
        }

        do {
            let data = try JSONEncoder.zibi.encode(recipes)
            try data.write(to: url, options: [.atomic])
            persistenceError = nil
        } catch {
            persistenceError = "Nie udało się zapisać receptur: \(error.localizedDescription)"
        }
    }
}

private extension JSONEncoder {
    static var zibi: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}

private extension JSONDecoder {
    static var zibi: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
