import SwiftUI

struct RecipesView: View {
    @Environment(RecipeStore.self) private var store
    @State private var showingEditor = false
    @State private var editingRecipe: Recipe?

    var body: some View {
        NavigationStack {
            Group {
                if store.recipes.isEmpty {
                    ContentUnavailableView(
                        "Brak receptur",
                        systemImage: "book.closed",
                        description: Text("Receptury zostaną przeniesione z kopii zapasowej dotychczasowego ZIBI. Możesz też dodać nową.")
                    )
                } else {
                    List {
                        ForEach(store.recipes.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }) { recipe in
                            Button {
                                editingRecipe = recipe
                            } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(recipe.name).font(.headline).foregroundStyle(.primary)
                                    Text("\(recipe.category) · \(recipe.milkLiters.formatted()) l mleka")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text("\(recipe.stages.count) etapów")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 4)
                            }
                            .swipeActions {
                                Button(role: .destructive) {
                                    store.delete(recipe)
                                } label: {
                                    Label("Usuń", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Receptury")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingEditor = true
                    } label: {
                        Label("Nowa", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingEditor) {
                RecipeEditorView()
            }
            .sheet(item: $editingRecipe) { recipe in
                RecipeEditorView(recipe: recipe)
            }
            .alert("Problem z zapisem", isPresented: Binding(
                get: { store.persistenceError != nil },
                set: { if !$0 { store.clearPersistenceError() } }
            )) {
                Button("OK") { store.clearPersistenceError() }
            } message: {
                Text(store.persistenceError ?? "")
            }
        }
    }
}

private struct RecipeEditorView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    private let original: Recipe?
    @State private var name: String
    @State private var category: String
    @State private var milkLiters: String
    @State private var notes: String

    private let categories = [
        "Sery miękkie", "Sery twarde", "Włoskie zwarowe",
        "Sery maziowe", "Sery pleśniowe"
    ]

    init(recipe: Recipe? = nil) {
        original = recipe
        _name = State(initialValue: recipe?.name ?? "")
        _category = State(initialValue: recipe?.category ?? "Sery miękkie")
        _milkLiters = State(initialValue: recipe.map { String($0.milkLiters) } ?? "7.5")
        _notes = State(initialValue: recipe?.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Podstawowe informacje") {
                    TextField("Nazwa sera", text: $name)
                    Picker("Kategoria", selection: $category) {
                        ForEach(categories, id: \.self) { Text($0) }
                    }
                    TextField("Ilość mleka (l)", text: $milkLiters)
                        .keyboardType(.decimalPad)
                }

                Section("Notatki technologiczne") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 110)
                }

                if let original, !original.stages.isEmpty {
                    Section("Etapy receptury") {
                        ForEach(original.stages) { stage in
                            VStack(alignment: .leading) {
                                Text(stage.name).font(.headline)
                                Text("\(stage.durationMinutes) min")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text(stage.instruction).font(.subheadline)
                            }
                        }
                        Text("Edytor etapów zostanie dodany w następnym etapie portowania.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(original == nil ? "Nowa receptura" : "Edytuj recepturę")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz", action: save)
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || parsedMilk <= 0)
                }
            }
        }
    }

    private var parsedMilk: Double {
        Double(milkLiters.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if var recipe = original {
            recipe.name = trimmedName
            recipe.category = category
            recipe.milkLiters = parsedMilk
            recipe.notes = notes
            store.update(recipe)
        } else {
            store.add(Recipe(name: trimmedName, category: category, milkLiters: parsedMilk, notes: notes))
        }
        dismiss()
    }
}
