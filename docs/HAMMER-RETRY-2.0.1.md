# Ekran przegranej i młotek za reklamę — 2.0.1 / kod 14

Najpierw pobierz **neon-block-master-2.0.1-hammer-test.apk**. Instaluje się obok
gry z Play (`com.neonblockmaster.puzzle.preview`), aktualizuje poprzedni APK
„2 Test” i zachowuje jego zapis. Nie odinstalowuj wersji sklepowej ani nie czyść
jej danych. Ten APK ma oficjalne jednostki testowe Google i wyłączone płatności.

## Nowy przebieg

Ekran pokazuje numer poziomu, brakujący cel, rzeczywistą planszę i „Twój wynik”.
Bezpośrednio pod wynikiem są darmowy restart oraz **jedna** oferta z etykietą
„Reklama”. Diagnostyka jest w **Ustawienia → Diagnostyka testera**.

- Przed wykorzystaniem ratunku reklama kontynuuje tę samą partię z wcześniej
  pokazanym efektem. Po jego wykorzystaniu oferta zmienia się na
  **„▶ Zacznij z młotkiem 3×3”**, z ikoną i opisem:
  „Obejrzyj reklamę i rozpocznij ten poziom z jednym młotkiem”.
- „Zagraj ponownie za darmo” jest stale dostępne, także przy braku sieci,
  podczas pobierania reklamy i po jej przerwaniu.
- Oferta reklamowa jest aktywna tylko przy gotowej reklamie. Zachowano
  istniejącą 60-sekundową przerwę między reklamami; status podaje pozostały
  czas. Osobny przycisk ponawia pobieranie bez restartu gry.
- **Tylko earned reward** rozpoczyna od nowa ten sam poziom: oryginalna plansza,
  pierwotne figury, cel i limit ruchów, wynik 0, nowy identyfikator próby i
  „Młotek ×1”. Zamknięcie bez earned lub błąd pozostawia ekran przegranej.
- Bonus jest przypisany do próby. Nie dodaje przedmiotu do zakupionego zapasu.
  Przy pierwszym wybraniu narzędzia gracz otrzymuje krótką podpowiedź i sam
  wskazuje środek obszaru 3×3. Krawędzie przycinają obszar do planszy.
  Usunięte oznaczone pola zaliczają cel; nie dopisuje się fikcyjnych punktów
  ani skasowanych linii. Młotek nie zużywa ruchu figury.
- Pusty obszar, dotyk poza planszą i anulowanie gestu nie zużywają bonusu.
  Prawidłowe użycie zapisuje zmienioną planszę i stan młotka w jednej operacji.
- Rozpoczęcie nagrodzonej próby, potwierdzenie źródłowej próby i licznik nagród
  zapisują się razem. Duplikat lub spóźniony callback nie uruchamia drugiej
  próby i nie zastępuje późniejszego darmowego restartu. Wyjście i ponowne
  uruchomienie zachowują nieużyty bonus lub jego zużycie.
- Bonus nie przechodzi do innego poziomu ani darmowego restartu. Kupione
  wcześniej młotki, monety, rekordy i Neon Plus pozostają oddzielne.

## Liczniki lokalne

Diagnostyka rozdziela:

| Grupa | Dostępna oferta | Kliknięcie | Faktyczne wyświetlenie SDK | Nagroda |
|---|---|---|---|---|
| Kontynuacja | `rescue.available_offers` | `rescue.clicks` | `rescue.shown` | `rescue.awarded` |
| Restart z młotkiem | `hammer_restart.offers` | `hammer_restart.clicks` | `hammer_restart.shown` | `hammer_restart.awarded` |

„Dostępna oferta” jest liczona raz na daną próbę, kiedy widoczna oferta staje
się aktywna. Odtworzenie ekranu lub kolejne sygnały ładowania nie zawyżają tej
liczby. Nowe liczniki dostępności obu ofert zaczynają się od tej aktualizacji.
Dawne `rescue.offers` nadal oznacza wszystkie pierwsze ekrany oferty, również
bez gotowej reklamy; diagnostyka zaznacza tę różnicę. `shown` pochodzi z
`on_ad_showed_full_screen_content`, nie z kliknięcia. Nagroda restartu oznacza
**zapisaną nową próbę**, a nie sam odebrany callback.

Zakres: tylko lokalny zapis urządzenia, bez serwera i wysyłania danych.
APK testowy ma osobne liczniki od gry z Play.

## Faktycznie wykonane testy

Uruchomiono Godot 4.6.3 na Linuxie, renderer OpenGL Compatibility / Mesa / Xvfb.
Na poziomie 4 wykonano błędne ruchy → kontynuację → kolejne błędne ruchy →
nowy ekran przegranej. Kontrolowane callbacki SDK przeszły przez prawdziwy
sterownik reklam: gotowa oferta → kliknięcie w UI → earned → nowa plansza →
kliknięcie „Młotek ×1” → dotyk wybranego obszaru → usunięcie pól i bonus ×0.
Zakupiony zapas 7 młotków pozostał bez zmian.

Sprawdzono osobno brak internetu i ponowienie, zamknięcie bez nagrody, błąd
wyświetlenia, natychmiastowy darmowy restart, duplikat i nieaktualny callback,
zapis przed/po użyciu, anulowanie dotyku oraz migrację starej partii 2.0.
Przeszły również testy pozostałych poziomów, reguł gry, zapisów i zakupów.
Układ sprawdzono w PL/EN, na profilu telefonu 20:9 i tabletów.

**To nie jest potwierdzenie emisji Google.** ADB nie wykrywa urządzenia;
nie ma dostępnego emulatora z usługami Google. Prawdziwej reklamy testowej
Google i jej nagrody na Androidzie nie uruchomiono. Zrzuty po kontrolowanym
callbacku mają podpis „TEST callbacków SDK • bez emisji reklamy Google”.
Zrzut `01-failure-unavailable.png` pokazuje faktyczny stan pulpitu bez SDK
Androida. Nie przedstawiamy kontrolowanych callbacków jako emisji Google.

Finalne APK/AAB sprawdzono pod kątem konfiguracji, natywnych modułów,
podpisu APK i wyrównania 16 KB; testy uruchomiono też na zasobach finalnego AAB.
Nie zmieniono profilu wieku, UMP, produkcyjnych identyfikatorów AdMob ani
publicznego klucza zakupów. Nie publikowano gry w Google Play.

## Test na telefonie

**Poziom 4 → przegraj → użyj ratunku za reklamę → przegraj ponownie →
„▶ Zacznij z młotkiem 3×3” (poczekaj na gotowość/przerwę reklam) → obejrzyj
reklamę do nagrody → „Młotek ×1” → wskaż obszar.**
Oczekiwane: nowa plansza i wynik 0, jeden młotek, po użyciu ×0; zapas kupionych
młotków bez zmian. Jeśli reklama nie ruszy: **Menu główne → Ustawienia →
Diagnostyka testera → Kopiuj szczegóły** i prześlij raport z etapem/błędem SDK
oraz osobnymi licznikami ofert.

## Aktualizacja przez Play

Paczka `neon-block-master-2.0.1-hammer-windows-signing.zip` zawiera AAB z pakietem
`com.neonblockmaster.puzzle`, wersją 2.0.1 i kodem 14, większym od ostatnio
przygotowanego kodu 13. Rozpakuj na Windows, uruchom `podpisz.cmd`, użyj
**dotychczasowego** klucza `NeonBlockMaster-Signing\neon-upload.p12` i hasła.
Do testów wewnętrznych prześlij `wynik\neon-block-master-2.0.1-play-signed.aab`.
Nie przesyłaj pliku unsigned. Prywatnego klucza i hasła nie ma w repozytorium.

Testy: `bash tools/test.sh`. Rzeczywisty UI i zrzuty:
`godot --path . --script tests/gui_hammer_restart.gd` (wymaga renderera).
