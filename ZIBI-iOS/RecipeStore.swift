import Foundation
import Observation

struct LegacyImportSummary {
    let importedRecipes: Int
    let skippedRecipes: Int
    let preservedOtherSections: [String: Int]
}

enum LegacyImportError: LocalizedError {
    case invalidJSON
    case unsupportedFormat
    case missingRecipes
    case invalidRecipe(Int)

    var errorDescription: String? {
        switch self {
        case .invalidJSON:
            return "Plik nie jest poprawnym dokumentem JSON."
        case .unsupportedFormat:
            return "To nie jest rozpoznawalna kopia aplikacji ZIBI."
        case .missingRecipes:
            return "Kopia nie zawiera listy receptur."
        case .invalidRecipe(let index):
            return "Receptura nr \(index) nie ma prawidłowej nazwy lub struktury."
        }
    }
}

@MainActor
@Observable
final class RecipeStore {
    private(set) var recipes: [Recipe] = []
    private(set) var persistenceError: String?

    private let fileName = "zibi-recipes.json"
    private let importedBackupName = "zibi-imported-web-backup.json"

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

    func importLegacyBackup(data: Data) throws -> LegacyImportSummary {
        let rootValue: Any
        do {
            rootValue = try JSONSerialization.jsonObject(with: data)
        } catch {
            throw LegacyImportError.invalidJSON
        }

        let root: [String: Any]
        if let oldArray = rootValue as? [[String: Any]] {
            root = ["recipes": oldArray]
        } else if let object = rootValue as? [String: Any] {
            root = object
        } else {
            throw LegacyImportError.unsupportedFormat
        }

        if let format = root["format"] as? String, format != "zibi-full-backup" {
            throw LegacyImportError.unsupportedFormat
        }

        guard let sourceRecipes = root["recipes"] as? [[String: Any]] else {
            throw LegacyImportError.missingRecipes
        }

        // Najpierw mapujemy i sprawdzamy całą listę. Błąd nie powoduje częściowego importu.
        let mapped = try sourceRecipes.enumerated().map { index, item -> Recipe in
            guard let name = item["name"] as? String,
                  !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw LegacyImportError.invalidRecipe(index + 1)
            }
            return Self.mapLegacyRecipe(item, name: name)
        }

        // Zachowujemy oryginalną kopię w całości, również sekcje jeszcze nieprzeniesione
        // do natywnego interfejsu (dojrzewalnia, produkcja, katalog kultur).
        guard let backupURL = documentsURL?.appendingPathComponent(importedBackupName) else {
            throw CocoaError(.fileWriteUnknown)
        }
        try data.write(to: backupURL, options: [.atomic])

        var knownLegacyIDs = Set(recipes.compactMap(\.legacyID))
        var importedCount = 0
        var skippedCount = 0
        for recipe in mapped {
            if let legacyID = recipe.legacyID, knownLegacyIDs.contains(legacyID) {
                skippedCount += 1
                continue
            }
            recipes.append(recipe)
            if let legacyID = recipe.legacyID {
                knownLegacyIDs.insert(legacyID)
            }
            importedCount += 1
        }
        save()

        let preserved = [
            "dojrzewalnia": (root["agingBatches"] as? [Any])?.count ?? 0,
            "dziennik produkcji": (root["productionEntries"] as? [Any])?.count ?? 0,
            "katalog kultur": (root["cultureProducts"] as? [Any])?.count ?? 0
        ]
        return LegacyImportSummary(
            importedRecipes: importedCount,
            skippedRecipes: skippedCount,
            preservedOtherSections: preserved
        )
    }

    private static func mapLegacyRecipe(_ item: [String: Any], name: String) -> Recipe {
        let baseVolume = number(item["baseVol"])
        let cultureDose = number(item["cultPerL"])
        let rennetDose = number(item["rennetPerL"])
        let stages = (item["stages"] as? [[String: Any]] ?? []).map { stage in
            RecipeStage(
                name: (stage["title"] as? String) ?? (stage["name"] as? String) ?? "Etap",
                durationMinutes: Int(number(stage["min"]) ?? number(stage["durationMinutes"]) ?? 0),
                milkTemperatureCelsius: number(stage["temp"]) ?? number(stage["milkTemperatureCelsius"]),
                inkbirdTemperatureCelsius: number(stage["ink"]) ?? number(stage["inkbirdTemperatureCelsius"]),
                instruction: (stage["instruction"] as? String) ?? (stage["note"] as? String) ?? ""
            )
        }

        let legacyID = string(item["id"]) ?? "name:" + name.trimmingCharacters(in: .whitespacesAndNewlines).folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
        let category = (item["category"] as? String) ?? "Sery miękkie"
        let volume = baseVolume ?? 7.5
        let notes = [item["notes"] as? String, item["extra"] as? String]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")

        return Recipe(
            name: name,
            category: category,
            milkLiters: volume,
            starterDose: nil,
            starterUnit: "jednostka do potwierdzenia",
            rennetDose: nil,
            rennetUnit: "jednostka do potwierdzenia",
            notes: notes,
            stages: stages,
            legacyID: legacyID,
            baseVolumeLiters: baseVolume,
            cultureDosePerLiter: cultureDose,
            rennetDosePerLiter: rennetDose,
            calciumChloridePerLiter: number(item["caPerL"]),
            saltPerLiter: number(item["saltPerL"]),
            targetPH: item["phTarget"] as? String,
            starterCultureProductID: item["starterCultureProductId"] as? String,
            ripeningCultureProductID: item["ripeningCultureProductId"] as? String,
            starterCultureDescription: item["starterCulture"] as? String,
            ripeningCultureDescription: item["ripeningCultures"] as? String,
            cultureNotes: item["cultureNotes"] as? String,
            extra: item["extra"] as? String,
            personalNotes: item["personalNotes"] as? String,
            qualityStatus: item["qualityStatus"] as? String
        )
    }

    private static func number(_ value: Any?) -> Double? {
        guard let value, !(value is NSNull) else { return nil }
        if let number = value as? NSNumber { return number.doubleValue }
        if let string = value as? String {
            return Double(string.replacingOccurrences(of: ",", with: "."))
        }
        return nil
    }

    private static func string(_ value: Any?) -> String? {
        guard let value, !(value is NSNull) else { return nil }
        if let string = value as? String { return string }
        if let number = value as? NSNumber { return number.stringValue }
        return nil
    }

    private var documentsURL: URL? {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    }

    private var fileURL: URL? {
        documentsURL?.appendingPathComponent(fileName)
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
