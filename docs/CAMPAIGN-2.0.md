# Neon Block Master 2.0 — kampania, kod wersji 13

Najpierw pobierz `neon-block-master-2.0-campaign-test.apk`. Ma osobny pakiet
`com.neonblockmaster.puzzle.preview` i instaluje się **obok** gry z Google Play.
Nie odinstalowuj wersji sklepowej i nie czyść jej danych. APK ma oddzielny zapis,
oficjalne jednostki testowe Google i wyłączone płatności. Jeżeli masz wcześniejszy
APK „2 Test”, ten plik aktualizuje go tym samym testowym podpisem.

Do aktualizacji gry z Play służy osobna paczka
`neon-block-master-2.0-campaign-windows-signing.zip`: rozpakuj na Windows,
uruchom `podpisz.cmd`, podaj hasło **istniejącego** klucza
`C:\Users\PC\NeonBlockMaster-Signing\neon-upload.p12`.
Do testów wewnętrznych **tej samej aplikacji** prześlij
`wynik/neon-block-master-2.0.0-play-signed.aab`.
Nie przesyłaj pliku z `unsigned` w nazwie. Wersja to 2.0.0, versionCode 13,
pakiet produkcyjny `com.neonblockmaster.puzzle`. Kod 13 przewyższa 1.5.0/code10
oraz wcześniej dostarczony podgląd 2.0/code12. Nie publikowano na produkcji.
Prywatnego klucza i hasła nie ma w źródłach, APK ani paczce AAB.

## Przebieg dla gracza

- Jeden duży przycisk „Graj — poziom X” uruchamia następny poziom lub wznawia
  bieżącą próbę, także po zamknięciu aplikacji. Sklep otwiera się na życzenie.
- Dziesięć poziomów pierwszego rozdziału: rzędy, kolumny, oznaczone pola,
  jednoczesne linie i ich kombinacje. Cel i liczba pozostałych ruchów są na planszy.
- Po zwycięstwie główny przycisk uruchamia następny poziom. Pierwsze ukończenie
  danego poziomu daje 20 monet. Za poziom 10 odblokowuje się kosmetyczny ION
  z podglądem rzeczywistych kolorów i przyciskiem „Użyj motywu”.
- Po przegranej widać brakujący cel i rzeczywistą planszę. Bezpłatna ponowna
  próba jest zawsze dostępna. Opcjonalny ratunek pokazuje figurę i legalne
  miejsce (zielony obrys) oraz daje 3 dodatkowe ruchy. Przy całkowicie pełnej
  planszy jawnie pokazuje usunięcie pomarańczowego obszaru 3×3 i pasującą figurę.
- Ratunek nie resetuje celu, wyniku ani próby. Jego przyznanie i wykorzystanie
  zapisują się razem z partią. Ponowne uruchomienie, drugi earned callback
  lub spóźniona nagroda poprzedniej próby nie dają kolejnego ratunku.
- Daily przyznaje pieczątkę za pierwsze ukończenie każdej daty. Pięć różnych,
  także niekolejnych dni odblokowuje TIDAL. Stare ukończone Daily również się
  liczą. Przerwa nie odbiera pieczątek. Daty pochodzą z lokalnego zegara.
- Classic, Time Attack i Daily zachowują dotychczasowe zasady. Kampania ma
  osobny zapis i nie kasuje poprzedniej dodatkowej rozgrywki. Zachowano rekordy,
  monety, pomocniki, Neon Plus, paragony zakupów i przywracanie uprawnienia.
  W kampanii obowiązuje limit i jednorazowy ratunek; plecak pomocników nadal
  służy Classic/Time Attack.

## Sprawdzone poziomy

Każdą sekwencję z pliku danych wykonano tym samym `PuzzleBoard.place`, którego
używa gra, również po serializacji i wznowieniu w połowie poziomu.

| Poziom | Nazwa | Ruchy rozwiązania | Wynik |
|---|---|---:|---:|
| 1 | Pierwsza linia | 1 | 130 |
| 2 | W górę! | 1 | 130 |
| 3 | Dwa piętra | 1 | 315 |
| 4 | Gwiazdy na planszy | 1 | 130 |
| 5 | Neonowy krzyż | 1 | 285 |
| 6 | Dwie wyspy | 2 | 320 |
| 7 | Neonowe wieże | 2 | 320 |
| 8 | Krzyż i linia | 2 | 485 |
| 9 | Schodki do gwiazd | 2 | 485 |
| 10 | Serce neonu | 4 | 700 |

To rozdział wprowadzający: pierwsze pięć krótkich poziomów uczy po jednej zasadzie.
Wszystkie poziomy są do ukończenia bez reklamy i zakupów. Definicje, początkowe
plansze, kolejność figur, limity i rozwiązania są w
`assets/campaign/chapter_01.json`. `index.json` wskazuje rozdziały; aby dodać
następny, dopisz jego plik z kolejnymi identyfikatorami do tej listy i uruchom
testy rozwiązań. Nie trzeba zmieniać silnika zasad.

## Co uruchomiono i sprawdzono

Godot 4.6.3, Linux, OpenGL Compatibility / Mesa llvmpipe / Xvfb. W działającej
grze ukończono poziomy 1–10 przez kontroler rozgrywki i zrobiono zrzuty ekranu.
Pełny przebieg poziom 1 → zwycięstwo → poziom 2 → przegrana → darmowa próba →
zwycięstwo sprawdzono również zdarzeniami wejścia dostarczanymi przez silnik.
To uruchomiona gra, a nie makieta lub wygenerowana grafika.

Sprawdzono dolny rząd, prawy dolny róg, podgląd/osadzenie, wszystkie kształty
i obroty miniatur, anulowanie gestu, drugi palec, zapis, wznowienie, migrację
1.5, zachowanie zakupów i niezależność zapisów trybów. Sprawdzono PL/EN,
profil telefonu 1080×2400 (20:9) i tabletów 800×1280 oraz 1600×2560.
Profile 7″ i 10″ oznaczają rozdzielczości testowe; nie są testem na fizycznym
panelu o tej przekątnej.

Na końcowych APK/AAB sprawdzono identyfikatory, kod wersji, dane wszystkich
poziomów, natywne moduły GMA/UMP/Billing, manifest, brak AD_ID, podpis APK,
wyrównanie ZIP/ELF 16 KB oraz zgodność skompilowanych skryptów gry obu wariantów.
Dodatkowo testy uruchomiono na zasobach wyjętych z finalnego AAB.

## Faktyczny wynik reklam i płatności

- **Test kodu:** przeszedł. Kontrolowane callbacki sprawdzają błąd sieci,
  odzyskanie połączenia bez restartu, pokazanie, zamknięcie bez nagrody,
  błąd wyświetlenia, earned i duplikaty. Osobno sprawdzono jednorazowy zapis
  ratunku, pełną planszę i nieaktualną próbę. To nie emisja Google.
- **Android / reklama testowa:** nie wykonano testu urządzeniowego. ADB nie
  wykrywa urządzenia; nie ma dostępnego emulatora z usługami Google.
  Faktycznego wyświetlenia reklamy i nagrody Google nie potwierdzono.
- **Emisja produkcyjna / przychód / płatności:** niepotwierdzone. AAB ma Twoje
  produkcyjne ID AdMob i dotychczasowy publiczny klucz Google Play. Nie ma
  dostępu do stanu konta AdMob ani do transakcji Twojego konta Play. Ceny
  pochodzą z Google Play; przy braku oferty zakup jest wyłączony. Nie używa się
  fikcyjnej ceny ani testowej transakcji jako dowodu prawdziwej sprzedaży.

Zachowano natywny most UMP na wątku UI Androida, test systemowego WebView,
diagnostykę JavascriptEngine i ścisły profil wszystkich odbiorców:
child-directed=true, under-age=true, G, npa=1. Błąd zgody pozostawia reklamy
wyłączone. Nie zmieniono ustawień wieku, by wymusić wyświetlenie reklamy.
Poprzedni komunikat JavascriptEngine nie dowodzi przyczyny aktualnego błędu
na Twoim telefonie; potrzebny jest raport z nowego APK.

Przycisk „Obejrzyj reklamę i graj dalej” jest aktywny tylko dla gotowej reklamy.
Podczas ładowania jest stan oczekiwania. Po błędzie osobny przycisk ponowienia
nie wymaga restartu gry. SDK earned jest jedyną drogą do nagrody; samo
kliknięcie, wyświetlenie lub zamknięcie jej nie przyznaje.

## Jeden test na Twoim telefonie

**Zainstaluj osobny APK → Graj (poziom 1: dokończ dolny rząd) → poziom 2:
ułóż trzy figury poza przygotowaną kolumną → ekran ratunku → poczekaj na
aktywną reklamę (lub „Ponów pobieranie”) → obejrzyj do nagrody i zamknij.**
Powinieneś wrócić do tej samej planszy i wyniku z nową figurą i 3 dodatkowymi
ruchami. Potem **Ustawienia → Diagnostyka testera → Kopiuj szczegóły** i prześlij
raport. Ten sam przycisk diagnostyki jest na ekranie ratunku. Przy błędzie
prześlij skopiowany raport zamiast samego komunikatu „niedostępna”.

Diagnostyka pokazuje starts/completed każdego poziomu oraz osobne liczniki:
`offers` = pierwsze pokazanie oferty w próbie (także gdy reklama niedostępna),
`clicks` = próba wyświetlenia gotowej reklamy, `SDK shown` = zdarzenie SDK
potwierdzające wyświetlenie, `saved earned rewards` = skutecznie zapisany ratunek.
Zakres: **ten lokalny zapis od aktualizacji kampanii**, bez własnego serwera,
bez wysyłania danych. Wariant APK testowego ma inne liczniki niż gra z Play.
Pod nim są wersja, etap i pełny błąd SDK z domeną/kodem/treścią oraz WebView.

## Budowanie i testy

`bash tools/test.sh` — reguły, zapisy, kampania, callbacki i płatności.
`godot --path . --script tests/gui_campaign.gd` — rzeczywiste zdarzenia pierwszego
przebiegu (wymaga renderera).
`godot --path . --script tests/capture_campaign.gd` — prawdziwe zrzuty i przejście
całego rozdziału; katalog wybiera `NEON_CAPTURE_OUTPUT`.

Eksport: Godot 4.6.3, JDK 21, Android SDK 36/build-tools 36.1.0.
Publiczne ustawienia produkcyjne: skopiuj `config/publishing.family.example.json`
do lokalnego `config/publishing.json`.
`python tools/build_v2.py --target production` eksportuje AAB do podpisania;
`--target test` eksportuje osobny niepodpisany APK (potem zipalign/apksigner
z kluczem testowym). Eksporty uruchamiaj kolejno, nie równocześnie; skrypt
przywraca konfiguracje po każdym eksporcie. Gotowy APK do pobrania jest już
podpisany. Klucz prywatny właściciela nigdy nie jest dołączany do projektu.
