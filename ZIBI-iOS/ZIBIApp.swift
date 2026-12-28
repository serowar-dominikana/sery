import SwiftUI

@main
struct ZIBIApp: App {
    @State private var recipeStore = RecipeStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(recipeStore)
                .preferredColorScheme(nil)
        }
    }
}
