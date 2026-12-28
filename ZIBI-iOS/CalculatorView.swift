import SwiftUI

struct CalculatorView: View {
    @Environment(RecipeStore.self) private var store
    @State private var selectedRecipeID: UUID?
    @State private var targetMilk = "7.5"

    private var selectedRecipe: Recipe? {
        store.recipes.first { $0.id == selectedRecipeID }
    }

    private var liters: Double {
        Double(targetMilk.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    private var scale: Double {
        guard let recipe = selectedRecipe, recipe.milkLiters > 0 else { return 0 }
        return liters / recipe.milkLiters
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Ilość mleka") {
                    TextField("Litry mleka", text: $targetMilk)
                        .keyboardType(.decimalPad)
                }

                Section("Receptura bazowa") {
                    if store.recipes.isEmpty {
                        Text("Najpierw dodaj recepturę w zakładce Receptury.")
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Wybierz ser", selection: $selectedRecipeID) {
                            Text("Wybierz recepturę").tag(UUID?.none)
                            ForEach(store.recipes) { recipe in
                                Text(recipe.name).tag(Optional(recipe.id))
                            }
                        }
                    }
                }

                if let recipe = selectedRecipe, liters > 0, recipe.milkLiters > 0 {
                    Section("Przeliczenie") {
                        LabeledContent("Współczynnik", value: scale.formatted(.number.precision(.fractionLength(3))))
                        if let dose = recipe.starterDose {
                            LabeledContent("Kultura startowa", value: "\((dose * scale).formatted(.number.precision(.fractionLength(3)))) \(recipe.starterUnit)")
                        } else {
                            Text("Dawka kultury nie została określona w recepturze.")
                                .foregroundStyle(.secondary)
                        }
                        if let dose = recipe.rennetDose {
                            LabeledContent("Podpuszczka", value: "\((dose * scale).formatted(.number.precision(.fractionLength(2)))) \(recipe.rennetUnit)")
                        } else {
                            Text("Dawka podpuszczki nie została określona w recepturze.")
                                .foregroundStyle(.secondary)
                        }
                        Text("To proporcjonalne przeliczenie danych zapisanych w recepturze, a nie automatyczna rekomendacja dawki producenta.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Kalkulator")
            .onAppear {
                if selectedRecipeID == nil {
                    selectedRecipeID = store.recipes.first?.id
                }
            }
            .onChange(of: store.recipes) { _, recipes in
                if selectedRecipeID == nil {
                    selectedRecipeID = recipes.first?.id
                }
            }
        }
    }
}
