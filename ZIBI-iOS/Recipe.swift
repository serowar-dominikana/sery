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

    // Pola zachowujące dane z dotychczasowej aplikacji webowej ZIBI.
    // Są opcjonalne, aby starsze lokalne pliki receptur nadal dawały się odczytać.
    var legacyID: String?
    var baseVolumeLiters: Double?
    var cultureDosePerLiter: Double?
    var rennetDosePerLiter: Double?
    var calciumChloridePerLiter: Double?
    var saltPerLiter: Double?
    var targetPH: String?
    var starterCultureProductID: String?
    var ripeningCultureProductID: String?
    var starterCultureDescription: String?
    var ripeningCultureDescription: String?
    var cultureNotes: String?
    var extra: String?
    var personalNotes: String?
    var qualityStatus: String?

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
        updatedAt: Date = .now,
        legacyID: String? = nil,
        baseVolumeLiters: Double? = nil,
        cultureDosePerLiter: Double? = nil,
        rennetDosePerLiter: Double? = nil,
        calciumChloridePerLiter: Double? = nil,
        saltPerLiter: Double? = nil,
        targetPH: String? = nil,
        starterCultureProductID: String? = nil,
        ripeningCultureProductID: String? = nil,
        starterCultureDescription: String? = nil,
        ripeningCultureDescription: String? = nil,
        cultureNotes: String? = nil,
        extra: String? = nil,
        personalNotes: String? = nil,
        qualityStatus: String? = nil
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
        self.legacyID = legacyID
        self.baseVolumeLiters = baseVolumeLiters
        self.cultureDosePerLiter = cultureDosePerLiter
        self.rennetDosePerLiter = rennetDosePerLiter
        self.calciumChloridePerLiter = calciumChloridePerLiter
        self.saltPerLiter = saltPerLiter
        self.targetPH = targetPH
        self.starterCultureProductID = starterCultureProductID
        self.ripeningCultureProductID = ripeningCultureProductID
        self.starterCultureDescription = starterCultureDescription
        self.ripeningCultureDescription = ripeningCultureDescription
        self.cultureNotes = cultureNotes
        self.extra = extra
        self.personalNotes = personalNotes
        self.qualityStatus = qualityStatus
    }
}
