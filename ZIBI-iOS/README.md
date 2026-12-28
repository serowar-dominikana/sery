# ZIBI – natywna aplikacja iOS

To jest początek natywnej wersji ZIBI napisanej w SwiftUI. **Nie używa WKWebView ani nie otwiera wersji GitHub Pages.** Aplikacja działa jako natywny interfejs i przechowuje swoje dane lokalnie na iPhonie.

## Ważne: etap prac

To jest fundament projektu, a nie pełny port dotychczasowej aplikacji webowej. Obecna wersja PWA pozostaje nietknięta. Na tym etapie przygotowane są:
- natywna nawigacja SwiftUI;
- lokalny katalog receptur;
- dodawanie, edycja i usuwanie receptur;
- model etapów technologicznych;
- lokalny zapis danych w pliku JSON w katalogu aplikacji.

Nie są jeszcze przeniesione: pełny kalkulator serowarski, minutnik i alarmy, dziennik produkcji, dojrzewalnia, katalog kultur, kalkulator solanki, raporty i import/export kopii zapasowych. Będą przenoszone etapami, z zachowaniem logiki i danych dotychczasowej wersji.

## Jak dodać pliki w Xcode

1. W Xcode utwórz projekt **iOS → App**, Product Name: `ZIBI`, Interface: **SwiftUI**, Language: **Swift**.
2. Ustaw minimalną wersję iOS na 17.0 lub nowszą.
3. W projekcie usuń lub zastąp przykładowe pliki `ZIBIApp.swift` i `ContentView.swift zawartością z tego katalogu.
4. Dodaj `Recipe.swift` i `RecipeStore.swift` do projektu (zaznacz „Copy items if needed”).
5. Upewnij się, że pliki są przypisane do targetu ZIBI.
6. Wybierz swój iPhone jako urządzenie uruchomieniowe i skonfiguruj **Signing & Capabilities → Team** na swoje Apple ID.

## Dane i bezpieczeństwo

Dane tej natywnej aplikacji są oddzielone od danych PWA. Nie usuwaj starej aplikacji ani jej danych. Przed przeniesieniem receptur przygotujemy kontrolowany import kopii JSON z ZIBI, tak aby niczego nie trzeba było przepisywać ręcznie.
