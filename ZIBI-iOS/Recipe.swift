import Foundation

struct RecipeStage: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var durationMinutes: Int
    var milkTemperatureCelsius: Double?
    var inkbirdTemperatureCelsius: Double?
    var instruction: String

    init(
        id: UUID = UUID(),
        name: String,
        durationMinutes: Int = 0,
        milkTemperatureCelsius: Double? = nil,
        inkbirdTemperatureCelsius: Double? = nil,
        instruction: String = ""
    ) {
        self.id = id
        self.name = name
        self.durationMinutes = durationMinutes
        self.milkTemperatureCelsius = milkTemperatureCelsius
        self.inkbirdTemperatureCelsius = inkbirdTemperatureCelsius
        self.instruction = instruction
    }
}

struct Recipe: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var category: String
    var milkLiters: Double
    var starterDose: Double?
    var starterUnit: String
    var rennetDose: Double?
    var rennetUnit: String
    var notes: String
    var stages: [RecipeStage]
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        category: String = "Sery miękkie",
        milkLiters: Double = 7.5,
        starterDose: Double? = nil,
        starterUnit: String = "g",
        rennetDose: Double? = nil,
        rennetUnit: String = "kropli",
        notes: String = "",
        stages: [RecipeStage] = [],
        updatedAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.milkLiters = milkLiters
        self.starterDose = starterDose
        self.starterUnit = starterUnit
        self.rennetDose = rennetDose
        self.rennetUnit = rennetUnit
        self.notes = notes
        self.stages = stages
        self.updatedAt = updatedAt
    }
}
