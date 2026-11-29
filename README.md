# Neon Block Master 2.1.0 / kod 18 — końcowy APK z boosterami

**[Zainstaluj neon-block-master-2.1.0-tactics-test.apk](neon-block-master-2.1.0-tactics-test.apk)** → Download raw. Jeden końcowy APK: Obrót, Cofnij, panel, doładowania, sklep trzech produktów i zachowane automatyczne co 2 partie / 0 sekund / 4 na sesję / 8 dziennie. Osobny pakiet `com.neonblockmaster.puzzle.preview`; aktualizuje wcześniejsze „2 Test” bez ruszania zapisów gry Play. Oficjalne reklamy demonstracyjne Google. Płatności w osobnym APK wyłączone — sprawdzaj je przez Play po podpisaniu AAB.

- **Obrót:** wybór figury, podgląd 90°, potwierdzenie; symetria/anulowanie bez kosztu. 1 darmowy obrót raz na zapis.
- **Cofnij:** odtwarza planszę, figury, wynik/combo, cele i RNG, także po linii i dobraniu nowej tacki. Kampania/Classic przed rozliczeniem. Nie powiela monet, ukończeń ani zużytych przedmiotów.
- **Boostery:** cztery przedmioty, jedna kontekstowa oferta, dokładnie 1 wybrany przedmiot po earned i osobna decyzja Użyj. Wspólny trwały limit 2 doładowań na próbę, także po cofnięciu i restarcie. Close/offline bez nagrody, pauza i wyciszenie podczas filmu.
- **Sklep:** zachowane Neon Plus i `rescue_pack_10_20` (10/20). Nowy **`tactical_pack_5_3`** (5 obrotów + 3 cofnięcia), produkt zużywalny. Proponowana cena Console 4,99 zł; runtime pokazuje wyłącznie cenę Billing i ukrywa brakującą ofertę. Bramka rodzica i restore zachowane.

[Pełna instrukcja, opis produktu i testy zakupów w wewnętrznej ścieżce Play](docs/TACTICS-2.1.0.md).

- [Panel i sklep — rzeczywiste zrzuty](tactics-2.1.0-preview/README.md) · [zrzuty ZIP](neon-block-master-2.1.0-tactics-screenshots.zip).
- [AAB aktualizacji i podpisywanie na Windows](neon-block-master-2.1.0-tactics-windows-signing.zip): rozpakuj → podpisz.cmd → istniejący klucz → wynik/neon-block-master-2.1.0-play-signed.aab do testów wewnętrznych gry `com.neonblockmaster.puzzle`. Nie publikowano produkcji Play, klucza/hasła nie ma w paczce.
- [Ikona nowego produktu 512×512 PNG](tactical-pack-icon-512.png).
- [Źródła ZIP](neon-block-master-2.1.0-tactics-source.zip) · [ta sama gałąź automatic-2.0.4](https://github.com/kogonowski52-png/puzle/tree/automatic-2.0.4) · [zmiany od 2.0.4](https://github.com/kogonowski52-png/puzle/compare/30c80fab0e47d9d3e95b7a26c455144a3ec95c52...automatic-2.0.4).
- [Raport JSON](neon-block-master-2.1.0-tactics-validation.json) · [logi](neon-block-master-2.1.0-tactics-test-evidence.zip) · [SHA-256](TACTICS-2.1.0-SHA256SUMS.txt).

**Wynik:** przeszły 76 sprawdzeń nowych mechanik/płatności, pełne regresje, 46 sprawdzeń automatycznych reklam oraz 14 sprawdzeń uruchomionego UI. Te same testy przeszły na skompilowanych skryptach końcowego AAB. Potwierdzono geometrię obrotu, cofanie linii/RNG/celów wszystkich 10 poziomów, brak powielania nagród, zapis i rollback, close/offline/duplicate earned, limit 2, przyznanie dokładnie 5/3 po restarcie, zachowanie 10/20, ukrycie niedostępnego zakupu i rodzica. Native Billing z trzecim produktem przebudowany przeciw rzeczywistym API; podpisy RSA również testowane.

**Faktycznej emisji Google i płatności Play na Androidzie nie potwierdzono — brak urządzenia/emulatora.** Testy używają kontrolowanych callbacków SDK i katalogu Billing; ceny na oznaczonych kadrach są testowe. APK ma prawdziwe moduły Android i oficjalne jednostki demonstracyjne. Nie udajemy emisji ani transakcji produkcyjnej. Raporty są lokalne, bez serwera.

W Play utwórz jednorazowy zużywalny produkt `tactical_pack_5_3`, nazwę **Pakiet taktyczny**, zwykłą opcję zakupu `standard` i propozycję 4,99 zł. Dokładny opis do wklejenia i kroki wewnętrznego testu/licencji są w instrukcji. Konta testera ścieżki i testera licencji powinny być tym samym kontem instalującym grę z Play.

Źródła: `4ed50fcdd757859d61a36bbb2ce5ec2b2aba2d7d`.

## Archiwum wcześniejszych wydań

Poniższe instrukcje odnoszą się do starszych wersji.

---

# Neon Block Master 2.0.4 / kod 17 — 2 partie, bez czekania

**[Pobierz APK testowy](neon-block-master-2.0.4-automatic-test.apk)** → Download raw. Oddzielny pakiet `com.neonblockmaster.puzzle.preview`, aktualizacja aplikacji „2 Test”, bez ruszania zapisów gry Play. Numer **2.0.4** w menu i diagnostyce. Oficjalne jednostki testowe Google; płatności w APK preview wyłączone.

**Automatyczna po 2 zakończonych partiach, minimalny aktywny czas 0 sekund.** Limity **4 automatyczne na sesję i 8 dziennie**. Działa po „Zagraj ponownie” i „Dalej” w kampanii oraz restarcie Classic/Time Attack. Dwie porażki tego samego poziomu są liczone oddzielnie, każda próba tylko raz. Wyjątek obejmuje faktyczny samouczek, zamiast całych poziomów 1–3. Neon Plus wyłącza wszystkie automatyczne.

Status pokazuje **„Próg czasu wyłączony”**, liczbę partii, gotowość AdMob, zużycie limitu sesji/dnia i dokładny ostatni powód pominięcia. Gotowa reklama jest pokazywana wyłącznie na wybranym przejściu. Brak cache lub błąd show oznacza natychmiastową planszę z zachowanym licznikiem; późniejsze pobranie niczego na niej nie otwiera. Pokazana rewarded zeruje licznik partii, lecz nie zużywa limitów automatycznych.

- [Wynik prób i instrukcja telefonu](docs/AUTOMATIC-2.0.4.md) · [raport JSON](neon-block-master-2.0.4-automatic-validation.json) · [logi](neon-block-master-2.0.4-automatic-test-evidence.zip) · [SHA-256](AUTOMATIC-2.0.4-SHA256SUMS.txt).
- [Prawdziwe zrzuty uruchomionego interfejsu](automatic-2.0.4-preview/README.md) · [zrzuty ZIP](neon-block-master-2.0.4-automatic-screenshots.zip).
- [Źródła ZIP](neon-block-master-2.0.4-automatic-source.zip) · [gałąź](https://github.com/kogonowski52-png/puzle/tree/automatic-2.0.4) · [zmiany od 2.0.3](https://github.com/kogonowski52-png/puzle/compare/auto-retry-2.0.3...automatic-2.0.4).
- [AAB do lokalnego podpisania — Windows](neon-block-master-2.0.4-automatic-windows-signing.zip): rozpakuj → podpisz.cmd → dotychczasowy klucz → wynik/neon-block-master-2.0.4-play-signed.aab do testów wewnętrznych tej samej aplikacji `com.neonblockmaster.puzzle`. Prywatnego klucza i hasła nie ma w paczce. Nie opublikowano niczego na produkcji Play.

**Wynik logiki:** dwie szybkie porażki poziomu 4, pierwszy restart od razu, drugi uruchamia ścieżkę gotowej reklamy i zamknięcie uruchamia dokładnie jedną nową próbę. Sekwencja dwóch rzeczywistych kliknięć w interfejsie: **878 ms**, bez sztucznego dodawania minut. Przeszły testy braku reklamy, późniejszego cache, błędu show, Neon Plus, granic 0/60/120 s, 4/sesję i 8/dzień, osobnych budżetów rewarded oraz zwycięstw 1 → 2 → reklama → 3 po samouczku. 46 sprawdzeń przebiegu i 71 monetyzacji, pełne regresje oraz testy na skompilowanych zasobach finalnego AAB — bez błędów.

**Faktycznej emisji Google na Androidzie nie potwierdzono:** ADB nie ma urządzeń; brak emulatora i KVM. Testy korzystają z kontrolowanych callbacków przez rzeczywisty adapter GDScript i nie potwierdzają przychodu. Liczniki gry są lokalne dla danego zapisu.

Test telefonu: na poziomie 4 sprawdź gotowość automatic w Statusie reklam; przy liczniku 0 przegraj dwa razy szybko i za każdym razem kliknij „Zagraj ponownie”. Za drugim razem gotowa jednostka demonstracyjna powinna się otworzyć. Jeśli nie: **Ustawienia → Status reklam → Kopiuj szczegóły** i prześlij raport. Wcześniejsze partie i pokazane rewarded wpływają na widoczne liczniki.

Źródła: `30c80fab0e47d9d3e95b7a26c455144a3ec95c52`.

## Archiwum wcześniejszych wydań

Poniższe progi 120/300 sekund i wcześniejsze limity dotyczą wyłącznie starych wersji.

---

# Neon Block Master 2.0.3 / kod 16 — reklamy także po porażce

**[Pobierz APK testowy](neon-block-master-2.0.3-auto-retry-test.apk)** → Download raw. Oddzielny pakiet `com.neonblockmaster.puzzle.preview`, aktualizacja „2 Test”, osobny zapis. Nie odinstalowuj gry Play. Oficjalne jednostki testowe Google; zakupy wyłączone w APK preview.

Nowe progi: **2 zakończone próby i 120 sekund aktywnej gry**. Działa przy „Zagraj ponownie” po porażce kampanii, „Dalej” po wygranej oraz restarcie Classic/Time Attack. Dwie porażki tego samego poziomu są liczone oddzielnie. Kontynuacja rewarded wznawia tę samą partię, bez automatycznej. Brak gotowej reklamy lub błąd show → natychmiastowa nowa plansza, bez resetu progów i bez spóźnionej emisji. Neon Plus i samouczek bez automatycznych. Limity 2/sesję i 4/dzień zachowane.

Status reklam pokazuje osobno automatyczną/rewarded, partie, czas, gotowość i konkretny powód pominięcia. Wersja **2.0.3** jest w diagnostyce i pod „Kopiuj szczegóły”.

- [AAB aktualizacji — paczka Windows do podpisania](neon-block-master-2.0.3-auto-retry-windows-signing.zip): rozpakuj → podpisz.cmd → dotychczasowy klucz → wynik/neon-block-master-2.0.3-play-signed.aab do testów wewnętrznych tej samej aplikacji `com.neonblockmaster.puzzle`. Klucza/hasła nie ma w paczce. Nie opublikowano niczego na produkcji Play.
- [Źródła ZIP](neon-block-master-2.0.3-auto-retry-source.zip) · [gałąź](https://github.com/kogonowski52-png/puzle/tree/auto-retry-2.0.3) · [zmiany](https://github.com/kogonowski52-png/puzle/compare/monetization-2.0.2...auto-retry-2.0.3).
- [Wynik prób i instrukcja telefonu](docs/AUTO-RETRY-2.0.3.md) · [raport JSON](neon-block-master-2.0.3-auto-retry-validation.json) · [logi testów](neon-block-master-2.0.3-auto-retry-test-evidence.zip) · [SHA-256](AUTO-RETRY-2.0.3-SHA256SUMS.txt).
- [Prawdziwe zrzuty uruchomionej wersji](auto-retry-2.0.3-preview/README.md) · [zrzuty ZIP](neon-block-master-2.0.3-auto-retry-screenshots.zip).

**Wynik:** przeszły testy kodu i uruchomionego interfejsu: dwie rzeczywiste porażki poziomu 4, 61+61 sekund w kontrolowanym zegarze, kliknięcia restartu, SDK showed/dismissed i dokładnie jedna nowa plansza. Sprawdzono także Classic/Time, brak cache, późniejsze pobranie, błąd show, progi/caps, zapis/zimny start i Neon Plus. 34 nowe sprawdzenia; pełne regresje przeszły także na skompilowanych zasobach końcowego AAB.

**Faktycznej reklamy Google na Androidzie nie potwierdzono: ADB nie ma urządzeń, emulator i KVM są niedostępne.** Testy używają kontrolowanych callbacków rzeczywistego adaptera GDScript. Nie potwierdzają przychodu ani emisji produkcyjnej. Liczniki gry są lokalne dla zapisu urządzenia.

Test telefonu: na poziomie 4 graj aktywnie łącznie ponad 120 s i po porażkach wybierz „Zagraj ponownie”. Jeśli reklamy nie będzie, **Ustawienia → Status reklam → Kopiuj szczegóły** i prześlij raport. Wcześniejsze ukończenia i wyświetlone rewarded wpływają na widoczne liczniki. Nie trzeba usuwać zapisów.

Źródła: `e69998584e8ddc91776f17c518bb9e7533b5df64`.

## Archiwum wcześniejszych wydań

Poniższe progi i instrukcje odnoszą się do starszych wersji.

---

# Neon Block Master 2.0.2 / kod 15 — wspólna monetyzacja

**[Pobierz APK testowy](neon-block-master-2.0.2-monetization-test.apk)** → Download raw. Instaluje się obok gry Play (`com.neonblockmaster.puzzle.preview`), aktualizuje „2 Test” i zachowuje jego zapis. Nie odinstalowuj gry sklepowej. Oficjalne jednostki testowe Google, zakupy wyłączone.

Wspólne limity: **3 zakończone partie i 5 minut aktywnej gry**, maksymalnie **2 automatyczne na sesję i 4 dziennie**. Automatyczna przy Dalej po wygranej kampanii; poziomy 1–3 bez niej. Brak gotowej reklamy oznacza natychmiastowe przejście, bez spóźnionej emisji na planszy. Każda pokazana rewarded zeruje progi, Neon Plus wyłącza automatyczne. Daily: **+80 monet raz na datę po earned**, podstawowa nagroda offline. Własny młotek na porażce, ceny Play, rodzic i restore zachowane.

- [AAB aktualizacji — Windows do podpisania](neon-block-master-2.0.2-monetization-windows-signing.zip) → rozpakuj → podpisz.cmd → dotychczasowy klucz → wynik/neon-block-master-2.0.2-play-signed.aab do testów wewnętrznych tej samej aplikacji `com.neonblockmaster.puzzle`.
- [Źródła ZIP](neon-block-master-2.0.2-monetization-source.zip) · [gałąź](https://github.com/kogonowski52-png/puzle/tree/monetization-2.0.2) · [zmiany](https://github.com/kogonowski52-png/puzle/compare/campaign-hammer-retry...monetization-2.0.2).
- [Krótki wynik prób i zakres danych lokalnych/globalnych](docs/MONETIZATION-2.0.2.md) · [raport JSON](neon-block-master-2.0.2-monetization-validation.json) · [logi](neon-block-master-2.0.2-monetization-test-evidence.zip) · [SHA-256](MONETIZATION-2.0.2-SHA256SUMS.txt).
- [Prawdziwe zrzuty uruchomionego interfejsu](monetization-2.0.2-preview/README.md) · [zrzuty ZIP](neon-block-master-2.0.2-monetization-screenshots.zip).

**Wynik:** testy kodu i uruchomionego interfejsu przeszły: limity, restart, brak gotowej reklamy, późniejsze pobranie, zamknięcie, Neon Plus, Daily dokładnie raz, młotek i przerwana płatność. Przeszły też na zasobach finalnego AAB. **Faktycznej emisji Google i płatności na Androidzie nie potwierdzono — brak urządzenia z usługami Google.** Zrzuty callbacków i zegara są oznaczone jako test.

Raporty gry są **lokalne dla tego zapisu**. Nie dodano serwera analityki. AdMob właściciela może raportować globalne emisje/przychód według jednostek, lecz wspólna jednostka rewarded nie dzieli naszych kontekstów ratunek/młotek/Daily. Pierwszego ruchu po reklamie nie mierzymy globalnie. Rzeczywiste zamówienia są w Play Console, bez odczytu konta w tej pracy.

Test telefonu: po co najmniej 3 wynikach i 5 minutach aktywnych plansz wybierz Dalej po wygranej kampanii 4+. Po Daily sprawdź +80 i jednorazowe odebranie po restarcie. Raport: Ustawienia → Diagnostyka testera → Kopiuj szczegóły. Prawdziwe zakupy i Neon Plus sprawdzaj z kontem testera licencji w wewnętrznym wydaniu Play.

Źródła: `cb4bebadee9cf8340286fc9d3f1c6d89f4490c09`.

Starsze wydania i instrukcje archiwalne poniżej:

---

# Neon Block Master 2.0.1 / kod 14 — restart z młotkiem

**[Pobierz nowy APK testowy](neon-block-master-2.0.1-hammer-test.apk)** → Download raw. Pakiet `com.neonblockmaster.puzzle.preview`: instaluje się obok gry z Play i aktualizuje poprzedni „2 Test” bez utraty jego zapisu. Nie odinstalowuj gry sklepowej. Oficjalne jednostki testowe Google; zakupy wyłączone.

Nowy ekran przegranej: „Poziom 4”, brakujący cel i „Twój wynik”. Darmowy restart jest stale dostępny. Widać jedną ofertę: kontynuację, a po jej wykorzystaniu **„▶ Zacznij z młotkiem 3×3”** z ikoną i etykietą „Reklama”. Earned rozpoczyna ten sam poziom od początku z jednym młotkiem przypisanym do próby. Zakupiony zapas pozostaje oddzielny. Zapis i potwierdzenie nagrody chronią przed drugim przyznaniem. Diagnostyka z osobnymi licznikami obu ofert jest w ustawieniach.

- [Nowy ekran przegranej — zrzut](hammer-2.0.1-preview/01-failure-unavailable.png) · [gotowa oferta — kontrolowany test SDK](hammer-2.0.1-preview/02-failure-ready-fixture.png) · [pełna galeria](hammer-2.0.1-preview/README.md) · [zrzuty ZIP](neon-block-master-2.0.1-hammer-screenshots.zip).
- [AAB aktualizacji — paczka Windows do podpisania](neon-block-master-2.0.1-hammer-windows-signing.zip) → rozpakuj → `podpisz.cmd` → istniejący klucz → `wynik/neon-block-master-2.0.1-play-signed.aab` do testów wewnętrznych tej samej gry. Produkcyjny pakiet `com.neonblockmaster.puzzle`, kod 14. Nie publikowano w Play.
- [Źródła ZIP](neon-block-master-2.0.1-hammer-source.zip) · [gałąź](https://github.com/kogonowski52-png/puzle/tree/campaign-hammer-retry) · [zmiany](https://github.com/kogonowski52-png/puzle/compare/campaign-2.0...campaign-hammer-retry).
- [Opis i test telefonu](docs/HAMMER-RETRY-2.0.1.md) · [raport](neon-block-master-2.0.1-hammer-validation.json) · [logi](neon-block-master-2.0.1-hammer-test-evidence.zip) · [SHA-256](HAMMER-2.0.1-SHA256SUMS.txt).

**Sprawdzono poziom 4 w uruchomionym Godot:** porażka po kontynuacji → kontrolowany callback reklamy → nowa plansza → jeden młotek → dotyk obszaru 3×3. Przeszły także testy braku sieci, przerwania, darmowego restartu, duplikatów, nieaktualnej próby i zapisu. Zapasy zakupione przez gracza pozostały bez zmian. Testy przeszły też na zasobach finalnego AAB. **Prawdziwej emisji i nagrody Google na Androidzie nie potwierdzono — brak urządzenia.** Zrzuty stanów po kontrolowanych callbackach mają odpowiednie oznaczenie.

Test telefonu: poziom 4 → przegraj → skorzystaj z kontynuacji → przegraj ponownie → „Zacznij z młotkiem 3×3” → obejrzyj do nagrody → Młotek ×1 → wskaż obszar. Zachowano 60 s przerwy między reklamami; darmowy restart działa od razu. Przy błędzie: **Menu → Ustawienia → Diagnostyka testera → Kopiuj szczegóły**.

Źródła: `5ddb383fbb4d83d6d3c7d0492cb53f66f5327c3d`.

Wcześniejsze wydania i instrukcje archiwalne poniżej:

---

# Neon Block Master 2.0 — kampania / kod wersji 13

**Najpierw [pobierz APK kampanii do telefonu](neon-block-master-2.0-campaign-test.apk)** → Download raw. Instaluje się **obok** gry z Google Play: osobny pakiet `com.neonblockmaster.puzzle.preview`, osobny zapis, oficjalne reklamy testowe Google, płatności wyłączone. **Nie odinstalowuj wersji sklepowej i nie czyść jej danych.** Wcześniejszy APK „2 Test” można zaktualizować tym plikiem.

Duży przycisk „Graj — poziom X”, 10 gotowych poziomów, cele na planszy, bezpłatna ponowna próba i konkretny ratunek za opcjonalną reklamę. ION za poziom 10; TIDAL za pięć różnych ukończonych Daily. Wszystkie poziomy mają rozwiązanie bez reklam i zakupów. Zachowano Neon Plus, monety, pomocniki i rekordy.

- **[AAB aktualizacji — paczka Windows do podpisania](neon-block-master-2.0-campaign-windows-signing.zip)** → rozpakuj → `podpisz.cmd` → użyj dotychczasowego klucza → do testów wewnętrznych tej samej gry prześlij `wynik/neon-block-master-2.0.0-play-signed.aab`. Pakiet `com.neonblockmaster.puzzle`, wersja 2.0.0/code13. Nie wysyłaj pliku unsigned.
- [Źródła ZIP](neon-block-master-2.0-campaign-source.zip) · [gałąź campaign-2.0](https://github.com/kogonowski52-png/puzle/tree/campaign-2.0) · [zmiany względem shop-1.5.0](https://github.com/kogonowski52-png/puzle/compare/shop-1.5.0...campaign-2.0).
- [Prawdziwe zrzuty: start, przeciąganie, ratunek, odblokowanie motywu](campaign-2.0-preview/README.md) · [zrzuty ZIP](neon-block-master-2.0-campaign-screenshots.zip).
- [Opis gry, poziomy i instrukcja telefonu](docs/CAMPAIGN-2.0.md) · [raport JSON](neon-block-master-2.0-campaign-validation.json) · [logi testów](neon-block-master-2.0-campaign-test-evidence.zip) · [sumy SHA-256](CAMPAIGN-2.0-SHA256SUMS.txt).

**Potwierdzono:** ukończenie poziomów 1–10 w Godot 4.6.3 na Linuxie, rzeczywiste sterowanie pierwszego przebiegu, zapis/wznowienie, ratunek raz na próbę, pieczątki, zgodność starych zapisów i zawartość finalnych APK/AAB. Sprawdzono również zasoby wyjęte z finalnego AAB. **Nie potwierdzono:** uruchomienia na Androidzie, faktycznej reklamy Google i transakcji Play — brak telefonu lub emulatora z usługami Google. Nie publikowano gry na produkcji.

**Test reklamy na telefonie:** Graj → poziom 1: dokończ dolny rząd → poziom 2: ułóż trzy figury poza przygotowaną kolumną → ratunek → poczekaj na aktywny przycisk reklamy (ewentualnie Ponów pobieranie) → obejrzyj do nagrody i zamknij. Oczekiwane: ta sama plansza/wynik, pasująca figura i 3 dodatkowe ruchy. **Ustawienia → Diagnostyka testera → Kopiuj szczegóły** (także przycisk na ekranie ratunku). Prześlij ten raport również przy błędzie. Liczniki obejmują tylko lokalny zapis i rozróżniają ofertę, kliknięcie, potwierdzenie wyświetlenia SDK i zapisaną nagrodę.

Źródła: `9b0aaa3b407ecc75021cc9757825bd9f6ee35c5f`.

Archiwalne pliki i instrukcje poprzednich wydań poniżej:

---

# Neon Block Master 2.0.0 / kod 12 — aktualizacja gry z Play

**Najpierw [pobierz paczkę Windows z AAB do podpisania](neon-block-master-2.0-windows-signing.zip)** → Download raw → rozpakuj → `podpisz.cmd`. Użyj **dotychczasowego** klucza. Do testów wewnętrznych **tej samej gry** prześlij `wynik/neon-block-master-2.0.0-play-signed.aab`. Pakiet pozostaje `com.neonblockmaster.puzzle`; zapisy i zakupy są zachowane. Nie odinstalowuj gry z Play.

Większa plansza, jasne klocki, miniatury mieszczące się w tackach, podgląd zgodny z osadzeniem, poprawione gesty i stan reklam. Nie publikowano na produkcji.

- **[APK 2.0 do telefonu — osobny test](neon-block-master-2.0-test.apk)** → Download raw. Pakiet `com.neonblockmaster.puzzle.preview`, instaluje się obok Play, osobny zapis, oficjalne reklamy testowe Google, płatności wyłączone. Nie generuje przychodu.
- [Źródła ZIP](neon-block-master-2.0-source.zip) · [gałąź redesign-2.0](https://github.com/kogonowski52-png/puzle/tree/redesign-2.0) · [zmiany względem 1.5.0](https://github.com/kogonowski52-png/puzle/compare/shop-1.5.0...redesign-2.0).
- [Cztery prawdziwe zrzuty oraz telefon/tablety](preview-2.0/README.md) · [zrzuty ZIP](neon-block-master-2.0-screenshots.zip).
- [Instrukcja i wynik testów](docs/UPDATE-2.0.md) · [raport JSON](neon-block-master-2.0-validation.json) · [logi weryfikacji](neon-block-master-2.0-test-evidence.zip) · [sumy SHA-256](UPDATE-2.0-SHA256SUMS.txt).

**Potwierdzono:** uruchomiony silnik i interfejs na pulpicie, logikę gry, migrację zapisów, stan nagród, zawartość finalnego AAB/APK i podpis APK. **Nie potwierdzono:** uruchomienia na Androidzie, wyświetlenia reklamy Google ani płatności — brak podłączonego urządzenia z usługami Google.

Test telefonu: **Pomocnicy → poczekaj na „Obejrzyj reklamę” → obejrzyj do nagrody → zamknij → sprawdź +1 Młotek i +2 Zmiany. Błąd: Status reklam → Kopiuj szczegóły.** Produkcyjne AAB ma Twoje rzeczywiste identyfikatory AdMob i klucz publiczny zakupów; sam poprawny build nie gwarantuje emisji/przychodu.

Źródła: `5a5a30342b7c7ca52d0c004f4f957a6b8dc884c9`.

Poniżej archiwalne pliki i instrukcje starszych wydań:

---

# Ikony produktów do Google Play

**[Pobierz obie ikony w ZIP](neon-block-master-product-icons.zip)** → Download raw.
Gotowe do formularzy produktów: PNG 32-bit, **512 × 512**, bez przezroczystości, każda poniżej 1 MB.

- [neon_plus.png](product-icons/neon_plus.png) → Neon Plus / `neon_plus`.
- [rescue_pack_10_20.png](product-icons/rescue_pack_10_20.png) → Duży pakiet / `rescue_pack_10_20`.

ZIP zawiera także oryginały w większej rozdzielczości. Do Play wybieraj pliki 512 × 512 z katalogu głównego ZIP. [Instrukcja](product-icons/README.txt). Nie potrzeba nowego AAB do dodania ikon ofert.

---

# Sklep 1.5.0 / kod 10 — najpierw testy wewnętrzne

Nowy sklep ma Neon Plus (bez reklam automatycznych, Galaxy + Nova), pakiet 10 Młotków + 20 Zmian, ekran rodzica i przywracanie Neon Plus. Publiczny klucz licencyjny jest dodany. **Produkty nie są jeszcze utworzone/aktywowane przez właściciela; płatności i uruchomienie na telefonie pozostają niepotwierdzone. Nie zastępuj tym bez testów wersji produkcyjnej 1.4.2.**

- **[Windows: pobierz paczkę AAB 1.5.0 do podpisania](neon-block-master-1.5.0-windows-signing.zip)** → Download raw. W ZIP zacznij od README.txt. Użyj dotychczasowego prywatnego klucza i wyślij podpisany wynik do testów wewnętrznych.
- **[APK 1.5.0 — podgląd sklepu](neon-block-master-1.5.0-shop-preview.apk)** → Download raw. Osobny podpis lokalny; instalacja zamiast wersji z Play może wymagać odinstalowania, które usuwa postęp. APK nie zastępuje testów płatności z wersji Play.
- **[Źródła 1.5.0](neon-block-master-1.5.0-shop-source.zip)** → Download raw. Publiczny klucz jest częścią aplikacji; prywatnego klucza/hasła nie ma w paczkach.
- [Instrukcja uruchomienia zakupów i ograniczenia](docs/SHOP-1.5.0.md) · [raport testów](shop-1.5.0-validation.json) · [sumy plików](SHOP-1.5.0-SHA256SUMS.txt).
- [Podgląd Premium](shop-preview/screenshot-09-premium-1.5-pl.png) · [Podgląd Galaxy](shop-preview/screenshot-10-galaxy-1.5-pl.png).

Sprawdzono 2798 kontroli gry i 110 sklepu zarówno w źródłach, jak i skompilowanych zasobach AAB; 22 testy Python obejmują 14 rzeczywistych prób podpisów RSA. Natywny most zbudowano przeciw rzeczywistym API; UI sprawdzono rendererem Godot na pulpicie. APK ma poprawne podpisy v2/v3 i wyrównanie 16 KB. **To nie jest potwierdzenie transakcji w Google Play, reklam, przychodu ani aktualnej zgodności Families.**

Wcześniejsze, oddzielne wydanie i kopia zapasowa 1.4.2 poniżej:

---

# Kopia zapasowa 1.4.2 / kod 9

**[Pobierz ZIP — projekt, podpisywanie, strona i materiały Google Play](neon-block-master-1.4.2-kopia-zapasowa.zip)** → **Download raw**.
**[Pobierz osobno instalator APK 1.4.2](neon-block-master-1.4.2.apk)** → **Download raw**.

Zachowaj oba pliki. W ZIP zacznij od `00-ZACZNIJ-TUTAJ.txt`.
**Osobno zrób prywatną kopię folderu `C:\Users\PC\NeonBlockMaster-Signing`, hasła klucza oraz folderu `wynik` z podpisanym AAB. Nie są w publicznej paczce.**

[Instrukcja kopii i odzyskiwania](docs/KOPIA-ZAPASOWA-1.4.2.txt) · [Weryfikacja ZIP](backup-1.4.2-validation.json).
ZIP zawiera źródła, natywne biblioteki i ich źródła, gotowy unsigned AAB kodu 9, skrypty Windows, materiały sklepu, stronę, publiczną konfigurację reklam, dokumentację i bundletool. Wymaga osobnej instalacji Godot/JDK/SDK do przyszłej kompilacji. Starsze raporty w paczce opisują stan historyczny.

---

# APK 1.4.2 do instalacji bezpośredniej

**[Pobierz APK 1.4.2](neon-block-master-1.4.2.apk)** → **Download raw**. Android 7+/ARM64, code 9.

**Osobny podpis instalacyjny:** instalacja może wymagać odinstalowania dotychczasowej gry, co usuwa lokalny postęp. APK nie jest podpisany kluczem właściciela ani kluczem Google Play. Konfiguracja reklam jest produkcyjna, z ID właściciela; emisja i przychód pozostają niepotwierdzone.

Zachowano wszystkie oryginalne zasoby, DEX i biblioteki z AAB 1.4.2. Sprawdzono manifest, podpisy v2/v3 i wyrównanie ZIP 16 KB. Nie wykonano testu na fizycznym telefonie. [Szczegóły](docs/APK-1.4.2.md) · [Raport](apk-1.4.2-validation.json).

---

# Neon Block Master 1.4.2 — poprawka reklam, code 9

**[Pobierz paczkę Windows 1.4.2](neon-block-master-1.4.2-windows-signing.zip)** → **Download raw**. Rozpakuj i uruchom `podpisz.cmd`, używając swojego istniejącego klucza upload. Wynik: `wynik/neon-block-master-1.4.2-play-signed.aab`. Zaktualizuj tę samą grę i używaną ścieżkę testową w Google Play. Klucz i hasło pozostają u właściciela; paczka sprawdza zgodność publicznego certyfikatu z poprzednim uploadem.

Naprawiono trzy problemy: brak eksportu wersji pluginu, podłączenie odpowiedzi UMP po żądaniu i podłączenie nagrody po rozpoczęciu pokazywania reklamy. **2798 sprawdzeń źródeł, 2798 sprawdzeń skompilowanych zasobów finalnego AAB, 21 testów Python i 12 testów podpisywania zaliczonych.** Testy z kontrolowanymi callbackami nie są prawdziwymi wyświetleniami Google. [Raport kontroli](docs/ADS-AUDIT-1.4.2.md).

**Zarabianie i rzeczywista emisja nadal nie zostały potwierdzone.** Właściciel nie instalował jeszcze wersji z Play. AAB ma jego produkcyjne ID, ale status AdMob, publiczny app-ads.txt/polityka i aktualna lista Families pozostają do sprawdzenia. Code9 jest niepodpisany do czasu uruchomienia paczki na komputerze właściciela; code8 był już podpisany i wysłany przez właściciela.

## app-ads.txt

Zrzut z AdMob potwierdza treść wpisu, a nie jego publikację. Dla używanego hosta wymagany adres to **https://kogonowski52-png.github.io/app-ads.txt**. Odczyt repozytorium głównej strony zwracał `Repository not found`; nie opublikowano go tam z tego środowiska. [Instrukcja dodania pliku](docs/APP-ADS.md), [gotowy plik](app-ads.txt) i **[cała gotowa strona GitHub](neon-block-master-github-site.zip)** do wgrania w repozytorium strony głównej. Paczka zawiera root app-ads.txt oraz stronę i politykę pod /puzle/.

## Aktualne pliki

- [AAB 1.4.2 z produkcyjnymi ID — unsigned](neon-block-master-1.4.2-production-candidate-unsigned.aab).
- [Źródła](neon-block-master-production-source.zip).
- [Materiały Play Console](neon-block-master-play-console.zip).
- [Strona i polityka](neon-block-master-production-website.zip).
- [Aktualny stan](production-readiness.json), [kontrola AAB](production-artifact-validation.json), [raport reklamy](production-ad-audit.json), [sumy](SHA256SUMS.txt).

Poprzednie pliki i raporty poniżej dotyczą historii przygotowania wersji 1.4.1.

---

# Podpisanie AAB na Windows — pierwszy upload

**[Pobierz paczkę Windows](neon-block-master-windows-signing.zip)** → **Download raw**. Rozpakuj całość i uruchom `podpisz.cmd`. Gdy brakuje JDK, instrukcja podaje instalację Microsoft OpenJDK 21 przez winget. Hasło ustawiasz i potwierdzasz na swoim komputerze. Klucz powstaje w `%USERPROFILE%\NeonBlockMaster-Signing\neon-upload.p12` i nie jest nigdzie wysyłany.

Podpisany AAB powstaje w folderze **wynik**, wraz z publicznym raportem. Zachowaj prywatną kopię klucza i hasła. **Nie wysyłaj klucza ani hasła na czat/GitHub.**

[Dokładna instrukcja Windows i dalsze kroki Play](docs/WINDOWS-PLAY.md). Dziewięć testów podpisywania zaliczono w PowerShell 7.4.6/JDK 21 na Linuksie; nie deklarujemy wykonanego testu natywnego Windows. Sprawdzono rzeczywisty podpis AAB, zachowanie zawartości paczki, ponowne użycie klucza, błędne hasło, potwierdzenie hasła i odrzucenie certyfikatu debugowego. [Raport](windows-signing-tests.json).

Samo podpisanie **nie potwierdza** Families, publicznego hostingu, ustawień kont ani zgody Google. Nie wysłano wydania do Play. Po pozostałych sprawdzeniach zacznij od testu wewnętrznego; wymagania konta i weryfikacja Google mogą uniemożliwić publiczny start tego samego dnia.

---

# Przygotowanie pierwszego wydania Google Play

**Dotychczasowy APK 1.4.1 nadal służy do testów i wyświetla oficjalne reklamy testowe Google.** Poniżej są osobne pliki z prawdziwymi ID właściciela, przygotowane do dalszego podpisania i kontroli przed Play.

- [AAB z produkcyjną konfiguracją — NIEPODPISANY KANDYDAT](neon-block-master-production-candidate-unsigned.aab). **Nie jest gotowy do wgrania do Play.**
- [Materiały Play Console: opisy PL/EN i grafiki](neon-block-master-play-console.zip).
- [Źródła wariantu produkcyjnego i narzędzia podpisywania/kontroli](neon-block-master-production-source.zip).
- [Strona i polityka dla wariantu produkcyjnego](neon-block-master-production-website.zip).
- [Aktualna instrukcja i pozostałe kroki](docs/PRODUCTION-PREP.md).
- [Raport gotowości](production-readiness.json) i [kontrola AAB](production-artifact-validation.json).

Potwierdzono w rzeczywistym AAB tryb production, trzy ID AdMob właściciela, brak debugowego podpisu/launchera, target API 36 i biblioteki 16 KB. 2771 sprawdzeń Godot i 21 testów Python przeszło. **Nie ma jeszcze podpisanego pliku do Play:** brakuje klucza upload, aktualnego sprawdzenia Families, potwierdzenia hostingu oraz ustawień/deklaracji kont. Nic nie wysłano do Play Console. Oczekiwane URL są wpisane w konfiguracji, ale dostęp do nich i do dokumentacji Google jest blokowany przez obecną sieć środowiska. app-ads.txt musi być w głównym katalogu hosta, nie tylko /puzle/.

---

# Neon Block Master — 1.4.1

**[Pobierz APK 1.4.1](neon-block-master-1.4.1.apk)** → **Download raw**. Zainstaluj jako aktualizację, bez usuwania gry. Code 8, ten sam certyfikat debugowy i zachowane zapisy. Android 7+, ARM64.

## WebView i reklamy

Odpowiedź na zgłoszenie `Unable to obtain a JavascriptEngine`: przed uruchomieniem AdMob aplikacja przygotowuje systemowy WebView na wątku UI i sprawdza wykonanie lokalnego JavaScript. Na Androidzie 9+ próbuje też oddzielić profil WebView według procesu. To poprawka sposobu przygotowania oraz diagnostyki; sam ogólny komunikat SDK nie ustala dokładnej przyczyny na telefonie.

W **POMOCNIKI → Status reklam / Ponów** są wersja WebView, wynik JS i pełny błąd SDK. Debug APK po ponownym błędzie próbuje zebrać ograniczony log SDK z własnego procesu. **Kopiuj szczegóły** kopiuje lokalny raport; nic nie jest automatycznie wysyłane. Naprawiono też nachodzenie długiego komunikatu na dolny przycisk.

**Nie potwierdzono jeszcze emisji 1.4.1 na fizycznym Samsungu.** Test lokalnego JS i testy mostka nie dowodzą wyświetlenia reklamy. APK używa oficjalnych jednostek testowych Google, które nie generują przychodu. Prawdziwe ID właściciela są zachowane do przyszłej konfiguracji produkcyjnej. Nie symulujemy reklam ani nagrody za błąd SDK.

## Nagrody

- Jedna ukończona reklama daje **1 Młotek 3×3 + 2 Zmiany klocków**; wyłącznie po earned-reward SDK.
- Młotek usuwa do 9 zajętych pól, Zmiana wymienia trzy figury bez kasowania planszy i wyniku.
- Pakiet startowy gratis; kolejny pakiet także za 90 monet zdobytych w grze.
- Pomocniki działają w Classic i Time Attack. Przy braku ruchów można wybrać ratunek; Daily pozostaje bez pomocników.

Zachowano działający launcher i lokalny raport awarii. Odbiorcy: dzieci od 3 lat i dorośli. Profil reklam nadal child-directed/under-age/G/npa=1, bez AD_ID.

## Weryfikacja i pliki

**2769 sprawdzeń Godot, 18 testów Python i 11 testów Android/Robolectric zaliczonych.** Zweryfikowano manifest i definicje klas DEX, podpis APK, AAB, wyrównanie 16 KB i zgodność skryptów w paczkach. Renderowane scenariusze błędów są jawnymi danymi testowymi UI, nie zdjęciami emisji reklamy.

- [Źródła](neon-block-master-source.zip).
- [Release AAB unsigned — konfiguracja testowa](neon-block-master-release-unsigned.aab).
- [Strona i polityka prywatności](neon-block-master-website.zip).
- [Opis poprawki i ograniczeń](docs/WEBVIEW-1.4.1.md).
- [Opis pomocników](docs/BOOSTERS-1.4.md).
- [SHA-256](SHA256SUMS.txt).

Wydawca: **Krystian Development**, **kogonowski52@gmail.com**. Do produkcji pozostają publiczne URL strony/polityki, weryfikacja Families dla dokładnej wersji SDK, konfiguracja AdMob/UMP, własny klucz upload oraz deklaracje Play/IARC. Pliki strony są na `gh-pages`; sam push nie potwierdza działającego hostingu. AAB nie jest gotowym, podpisanym wydaniem Google Play.
