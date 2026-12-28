# ZIBI – natywna aplikacja iOS

## Otwieranie projektu

W repozytorium znajduje się gotowy projekt Xcode: `ZIBI.xcodeproj`.

1. Pobierz ZIP tej gałęzi z GitHuba: `ios/native-swiftui-foundation`.
2. Rozpakuj archiwum na Macu.
3. Otwórz plik `ZIBI.xcodeproj`.
4. W Xcode wybierz projekt **ZIBI**, następnie target **ZIBI** → **Signing & Capabilities**.
5. W polu **Team** wybierz swoje Apple ID / Personal Team. Jeśli Xcode poprosi o Bundle Identifier, pozostaw `pl.serowar.zibi` albo zmień na własny unikalny identyfikator.
6. Podłącz iPhone'a przewodem, zaakceptuj komunikat „Zaufaj temu komputerowi” i wybierz iPhone'a jako urządzenie uruchomieniowe.
7. Naciśnij ▶ **Run**.

Do prywatnego testowania nie trzeba publikować aplikacji w App Store. Darmowe podpisywanie Apple ID ma ograniczenia czasowe i może wymagać ponownego podpisania aplikacji po wygaśnięciu profilu.

## Co zawiera obecny fundament

- natywny interfejs SwiftUI (bez WKWebView i bez otwierania strony internetowej);
- zakładki Start, Receptury, Kalkulator, Produkcja i Dojrzewalnia;
- model receptury i etapów;
- lokalny zapis receptur w pliku JSON;
- dodawanie, podstawowa edycja i usuwanie receptur;
- prosty przelicznik proporcjonalny dawek wpisanych w recepturze.

## Co jest jeszcze do przeniesienia

To nie jest jeszcze pełny zamiennik dotychczasowego ZIBI. W kolejnych etapach trzeba przenieść i przetestować:
- kompletną bazę receptur oraz edytor wszystkich etapów;
- katalog kultur i dawki preparatów;
- kalkulator serowarski, kąpiel wodną i rampy temperatury dla Inkbird ISV-200W;
- minutnik, alarmy i przypomnienia;
- dziennik produkcji i raporty;
- dojrzewalnię;
- kalkulator solanki i soli;
- import/eksport kopii zapasowej, w tym bezpieczny import danych z dotychczasowej aplikacji.

**Nie kasuj dotychczasowej aplikacji webowej ani jej danych.** Natywna aplikacja ma osobny magazyn danych. Import kopii JSON przygotujemy przed przenoszeniem Twoich właściwych receptur i dzienników.

## Zasada projektu

Wersja webowa jest źródłem istniejącej logiki i funkcji, ale aplikacja iOS jest rozwijana osobno. Nie scalaj tej gałęzi z wersją webową i nie publikuj jej na GitHub Pages.
