# Automatyczne reklamy po porażce — 2.0.3 / kod 16

Najpierw pobierz **neon-block-master-2.0.3-auto-retry-test.apk**. Aktualizuje
aplikację „Neon Block Master 2 Test”, pakiet `com.neonblockmaster.puzzle.preview`.
Instaluje się obok gry Google Play i ma oddzielny zapis. Nie odinstalowuj wersji
sklepowej. APK używa oficjalnych jednostek testowych Google; zakupy są wyłączone.

## Co działa inaczej

Progi w jednym miejscu: `scripts/ad_policy.gd → LIMITS`:

| Warunek | Wartość |
|---|---:|
| Faktycznie zakończone, różne próby | 2 |
| Aktywna rozgrywka od ostatniej pokazanej reklamy pełnoekranowej | 120 sekund |
| Limit automatycznych na uruchomienie procesu | 2 |
| Zapisany limit dzienny | 4 |
| Kampania bez automatycznych | poziomy 1–3 |

Wymagane są jednocześnie liczba prób i czas. Teraz reklama może pojawić się
przed **restartem po porażce w kampanii**, a także przy **Dalej po zwycięstwie**
i **kolejnej partii Classic/Time Attack**. Dwie porażki tego samego poziomu to
różne próby i obie się liczą. Daily zachowuje dobrowolne podwojenie monet;
nie dodano automatycznej do tego wyboru.

Wygrana jest zapisywana od razu. Porażka, którą nadal można kontynuować,
zostaje rozliczona przy wyborze restartu/zastąpienia próby. Samo otwarcie
oferty ratunku nie kończy ponownie tej samej partii. Każda próba ma własny
identyfikator i trwały znacznik rozliczenia w zapisie planszy; dodatkowy rejestr
ostatnich 256 zakończeń nie jest kasowany
przez reklamy. Dzięki temu powtórzone przyciski/callbacki i ponowne uruchomienie
nie naliczają bieżącej zakończonej próby drugi raz. Zapisana porażka jest
rozliczana także wtedy, gdy nową partię wybrano po zimnym uruchomieniu.

„Kontynuuj tę partię” wybiera wyłącznie rewarded i zachowuje próbę. Oferta
nowej próby z młotkiem także pozostaje dobrowolną rewarded; nie uruchamia
przed nią automatycznej. Po rzeczywistym zdarzeniu **SDK showed** dowolnej
reklamy pełnoekranowej zerują się oba progi. Sam earned, pobranie, brak
reklamy ani błąd wyświetlenia nie udają emisji. Zamknięcie rewarded bez
nagrody zeruje progi, jeśli reklama faktycznie została pokazana, ale nie
przyznaje przedmiotów.

Reklamy są pobierane z wyprzedzeniem. Brak gotowej reklamy oznacza natychmiastową
nową planszę. Późniejsze pobranie niczego na niej nie otwiera. Błąd show
również kontynuuje grę i zachowuje progi. Powtórzone SDK showed/dismissed nie
zliczają dwóch reklam i nie uruchamiają dwóch poziomów. Neon Plus nadal
wyłącza automatyczne. Nie zmieniono Billing, produktów, UMP ani konfiguracji
dla odbiorców mieszanych/dzieci.

Czas nie rośnie na wyniku, pauzie, w tle, sklepie, reklamie ani na już
przegranej planszy podczas wybierania młotka. Liczy się aktywna plansza.

## Diagnostyka

**Ustawienia → Status reklam**: osobno automatyczna i rewarded; liczba partii,
czas, gotowość AdMob oraz zachowany w zapisie powód ostatniego pominięcia.
Przykład: `Partie 2/2 · aktywny czas 85/120 s` i `za mało czasu`. Błędy show
zachowują domenę, kod i wiadomość SDK. Pełne błędy i etap są w przewijanym
raporcie oraz pod „Kopiuj szczegóły”. Raport zawiera numer **2.0.3**.
Liczniki są **lokalne dla danego zapisu urządzenia**, nie są statystykami
wszystkich graczy. Nie dodano serwera ani wysyłania danych.

## Co sprawdzono i czego nie potwierdzono

Uruchomiono Godot 4.6.3 na Linuxie, głównie testy headless oraz prawdziwy
interfejs OpenGL/Mesa/Xvfb. Testy wykorzystują rzeczywisty adapter GDScript
reklam z kontrolowanymi callbackami SDK. Czas 122 s jest podawany do tego
samego zegara aktywnej gry przez skrypt testowy — nie udajemy dwuminutowej
próby na telefonie.

- Poziom 4: dwa razy ten sam zestaw trzech błędnych ruchów, 61 + 61 s aktywnej
  gry, rzeczywiste kliknięcia „Zagraj ponownie”, callback interstitial showed,
  dwa dismiss i dokładnie jedna nowa próba poziomu 4.
- Wygrana → Dalej, przegrana → restart Classic i koniec Time Attack → restart.
- Rewarded continuation przy gotowej automatycznej: tylko rewarded, ten sam
  identyfikator próby i wspólny reset progów.
- Brak pobranej reklamy / stan offline: natychmiastowa plansza; późniejszy cache
  nie wywołuje emisji. Błąd show Google domain / kod 0 pozostawia progi i jest
  widoczny w diagnostyce.
- Podwójne callbacks, zapis/odczyt, zimny start po zapisanej porażce, Neon Plus,
  progi czasu i partii, limity sesji i dnia oraz chroniony samouczek.
- Regresje 10 poziomów, sterowania, zakupów i nagród: `bash tools/test.sh`.
- Prawdziwe zrzuty interfejsu w profilu telefonu 720×1280, 20:9 1080×2400 oraz
  tabletów 800×1280 i 1600×2560. Sceny callbacków są oznaczone na obrazach.
- Zweryfikowano podpis APK, pakiet i wersję, oficjalne jednostki Google,
  definicje natywnych modułów, zgodność 16 KB oraz tożsamość skompilowanych
  skryptów gry w APK testowym i AAB wydaniowym. Testy uruchomiono ponownie na
  zasobach wyciągniętych z końcowego AAB.

**Nie potwierdzono faktycznego wyświetlenia reklamy Google na Androidzie.**
ADB nie ma podłączonego urządzenia; brak emulatora i `/dev/kvm`.
Nie potwierdzono emisji produkcyjnej ani przychodów na koncie AdMob.
Test callbacków nie zastępuje tych potwierdzeń.

**Próba telefonu:** w osobnym APK przejdź poziomy 1–3, na poziomie 4 zagraj
łącznie ponad 120 sekund aktywnie i po porażkach wybierz „Zagraj ponownie”.
Sprawdź, czy pojawi się testowa reklama Google i czy zamknięcie wróci do poziomu
4. Jeżeli nie: **Ustawienia → Status reklam → Kopiuj szczegóły**, wklej raport.
Wcześniejsze ukończenia i pokazane rewarded wpływają na widoczne liczniki;
porażkę rozlicza dopiero wybór restartu. Limity dzienne nadal obowiązują.

## Aktualizacja właściciela

Źródła: gałąź `auto-retry-2.0.3`. Wersja **2.0.3**, `versionCode=16` (ostatni
znany w repozytorium: 15). AAB zachowuje `com.neonblockmaster.puzzle`, zapisy,
rekordy, monety, pomocniki i Neon Plus. Produkcyjne jednostki AdMob pozostają
w AAB, a testowe w osobnym APK.

`neon-block-master-2.0.3-auto-retry-windows-signing.zip` → rozpakuj →
`podpisz.cmd` → dotychczasowy lokalny klucz → plik
`wynik/neon-block-master-2.0.3-play-signed.aab` do testów wewnętrznych Play.
Klucz ani hasło nie są w paczce i nie należy ich przesyłać na czat/GitHub.
Oczekiwany publiczny SHA-256 certyfikatu upload pozostaje
`813efb0ae5ebf0cba2c270a7492d623a94053b46417bc00053c541c567fee467`.
Nie opublikowano niczego na produkcji Google Play.
