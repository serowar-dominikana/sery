import SwiftUI

private enum ZIBITab: Hashable {
    case home, recipes, calculator, production, aging
}

struct ContentView: View {
    @Environment(RecipeStore.self) private var store
    @State private var selectedTab: ZIBITab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            homeView
                .tabItem { Label("Start", systemImage: "house.fill") }
                .tag(ZIBITab.home)

            RecipesView()
                .tabItem { Label("Receptury", systemImage: "book.closed.fill") }
                .tag(ZIBITab.recipes)

            CalculatorView()
                .tabItem { Label("Kalkulator", systemImage: "function") }
                .tag(ZIBITab.calculator)

            ComingSoonView(
                title: "Produkcja",
                detail: "W tym module przeniesiemy dziennik produkcji, pomiary i raporty technologiczne.",
                symbol: "clipboard"
            )
            .tabItem { Label("Produkcja", systemImage: "clipboard") }
            .tag(ZIBITab.production)

            ComingSoonView(
                title: "Dojrzewalnia",
                detail: "Tutaj zostanie przeniesiony dziennik partii, harmonogramy pielęgnacji i przypomnienia.",
                symbol: "humidity"
            )
            .tabItem { Label("Dojrzewalnia", systemImage: "humidity") }
            .tag(ZIBITab.aging)
        }
        .tint(Color(red: 0.62, green: 0.39, blue: 0.19))
    }

    private var homeView: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 14) {
                        Image(systemName: "circle.hexagongrid.fill")
                            .font(.system(size: 34))
                            .foregroundStyle(.white)
                            .frame(width: 64, height: 64)
                            .background(Color(red: 0.13, green: 0.29, blue: 0.27), in: RoundedRectangle(cornerRadius: 18))
                        VStack(alignment: .leading, spacing: 4) {
                            Text("ZIBI").font(.largeTitle.bold())
                            Text("Asystent serowarski").foregroundStyle(.secondary)
                        }
                    }
                    .padding(.top, 8)

                    HStack(spacing: 12) {
                        SummaryTile(title: "Receptury", value: "\(store.recipes.count)", symbol: "book.closed")
                        SummaryTile(title: "Etapy", value: "\(store.recipes.reduce(0) { $0 + $1.stages.count })", symbol: "list.number")
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Wersja natywna").font(.headline)
                        Text("Budujemy ZIBI jako prawdziwą aplikację iOS w SwiftUI. Nie jest to strona internetowa opakowana w aplikację.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("Kolejne moduły będą przenoszone etapami. Dotychczasowa wersja webowa i jej dane pozostają bez zmian.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
                }
                .padding()
            }
            .navigationTitle("ZIBI")
        }
    }
}

private struct SummaryTile: View {
    let title: String
    let value: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol).foregroundStyle(.secondary)
            Text(value).font(.title.bold()).monospacedDigit()
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct ComingSoonView: View {
    let title: String
    let detail: String
    let symbol: String

    var body: some View {
        NavigationStack {
            ContentUnavailableView(title, systemImage: symbol, description: Text(detail))
                .navigationTitle(title)
        }
    }
}
