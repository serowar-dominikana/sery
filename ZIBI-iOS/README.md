# ZIBI – natywna aplikacja iOS

## Otwieranie projektu

W repozytorium znajduje się projekt Xcode: \`ZIBI.xcodeproj\`.

1. Pobierz ZIP gałęzi \`ios/native-recipe-import\` z GitHuba.
2. Rozpakuj archiwum na Macu.
3. Otwórz plik \`ZIBI.xcodeproj\`.
4. W Xcode wybierz projekt **ZIBI**, następnie target **ZIBI** → **Signing & Capabilities**.
5. W polu **Team** wybierz swoje Apple ID / Personal Team.
6. Podłącz iPhone'a i wybierz go jako urządzenie uruchomieniowe.
7. Naciśnij ▶ **Run**.

## Co zawiera ten etap

- natywny interfejs SwiftUI (bez WKWebView);
- lokalny zapis receptur;
- import pliku JSON eksportowanego przez dotychczasowe ZIBI;
- mapowanie identyfikatorów, kategorii, bazowej ilości mleka, dawek na litr, pH, przypisań kultur, notatek i etapów;
- zachowanie oryginalnej kopii JSON w katalogu dokumentów aplikacji;
- bezpieczne scalanie: receptury o już zaimportowanym identyfikatorze nie są dodawane ponownie.

Importowana kopia ZIBI może zawierać także dziennik produkcji, dojrzewalnię i katalog kultur. Na tym etapie te sekcje są zachowywane w oryginalnym pliku kopii, ale ich natywne ekrany i modele nie są jeszcze zaimplementowane.

## Ważne ograniczenia

To nadal etap rozwoju, a nie gotowy zamiennik całej aplikacji webowej. Edytor wszystkich pól receptury i etapów, pozostałe moduły, eksport natywny oraz pełne testy wymagają dalszej pracy. Projekt nie został tutaj skompilowany w Xcode ani przetestowany na iPhonie.

**Nie kasuj dotychczasowej aplikacji webowej ani jej danych.** Wersja iOS jest rozwijana osobno; tej gałęzi nie należy scalać z \`main\` ani publikować na GitHub Pages.
