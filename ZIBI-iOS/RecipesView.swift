import SwiftUI
import UniformTypeIdentifiers

struct RecipesView: View {
    @Environment(RecipeStore.self) private var store
    @State private var showingEditor = false
    @State private var editingRecipe: Recipe?
    @State private var showingImporter = false
    @State private var importMessage = ""
    @State private var showingImportResult = false

    var body: some View {
        NavigationStack {
            Group {
                if store.recipes.isEmpty {
                    ContentUnavailableView(
                        "Brak receptur",
                        systemImage: "book.closed",
                        description: Text("Zaimportuj kopię JSON z dotychczasowego ZIBI albo dodaj nową recepturę.")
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
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        showingImporter = true
                    } label: {
                        Label("Importuj", systemImage: "square.and.arrow.down")
                    }
                    Button {
                        showingEditor = true
                    } label: {
                        Label("Nowa", systemImage: "plus")
                    }
                }
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                do {
                    guard let url = try result.get().first else { return }
                    let accessed = url.startAccessingSecurityScopedResource()
                    defer { if accessed { url.stopAccessingSecurityScopedResource() } }
                    let data = try Data(contentsOf: url)
                    let summary = try store.importLegacyBackup(data: data)
                    let preserved = summary.preservedOtherSections
                        .map { "\($0.key): \($0.value)" }
                        .joined(separator: "\n")
                    importMessage = """
                    Dodano receptury: \(summary.importedRecipes)
                    Pominięto już istniejące: \(summary.skippedRecipes)

                    Oryginalna kopia została zachowana w pamięci aplikacji.
                    Pozostałe dane w kopii:
                    \(preserved)
                    """
                    showingImportResult = true
                } catch {
                    importMessage = "Import nie został wykonany.\n\(error.localizedDescription)"
                    showingImportResult = true
                }
            }
            .alert("Wynik importu ZIBI", isPresented: $showingImportResult) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(importMessage)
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
                            VStack(alignment: .leading, spacing: 5) {
                                Text(stage.name).font(.headline)
                                Text("Czas: \(stage.durationMinutes) min")
                                    .font(.caption)
                                if let milkTemp = stage.milkTemperatureCelsius {
                                    Text("Temperatura mleka: \(milkTemp.formatted()) °C")
                                        .font(.subheadline)
                                }
                                if let bathTemp = stage.inkbirdTemperatureCelsius {
                                    Text("Nastawa Inkbird: \(bathTemp.formatted()) °C")
                                        .font(.subheadline)
                                }
                                if !stage.instruction.isEmpty {
                                    Text(stage.instruction).font(.subheadline)
                                }
                            }
                            .padding(.vertical, 3)
                        }
                        Text("Pełna edycja etapów i ich parametrów będzie kolejnym modułem.")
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
