# Neon Block Master 2.0.4 / kod 17 — 2 partie, bez progu czasu

Pierwszy plik do pobrania: **neon-block-master-2.0.4-automatic-test.apk**.
Instaluje się obok wersji sklepowej jako `com.neonblockmaster.puzzle.preview`
i aktualizuje wcześniejsze „Neon Block Master 2 Test”. Osobny zapis, oficjalne
jednostki testowe Google i wyłączone płatności. Nie odinstalowuj gry z Play.
Numer 2.0.4 jest w menu APK testowego i w diagnostyce.

## Bieżące zasady

Wszystkie wartości są w `scripts/ad_policy.gd → LIMITS`:

| Ustawienie | Wartość |
|---|---:|
| Zakończone różne partie do następnej automatycznej | 2 |
| Minimalny aktywny czas | 0 sekund — próg całkowicie wyłączony |
| Automatyczne na sesję procesu aplikacji | 4 |
| Automatyczne na lokalny dzień urządzenia | 8 |
| Ochrona | faktyczny samouczek, zamiast poziomów 1–3 |

Z kodu kwalifikowania automatycznej usunięto sprawdzanie aktywnego czasu.
Nie ma także dodatkowej przerwy 60 sekund ani zależności od czasu ostatniej
rewarded. Zachowany historyczny licznik aktywnego czasu służy zgodności zapisu;
nie decyduje o emisji. Diagnostyka pokazuje **„Próg czasu wyłączony”**.

Automatyczna jest możliwa wyłącznie przy wybranym przejściu z wyniku:
„Zagraj ponownie” po porażce kampanii, „Dalej” po wygranej oraz restart
Classic/Time Attack. Wygrane i porażki, także na tym samym poziomie, zasilają
wspólny licznik. Trwały identyfikator próby, znacznik rozliczenia w planszy
i rejestr ostatnich zakończeń chronią przed wielokrotnym naliczaniem.
Porażka z dostępną kontynuacją zostaje rozliczona przy wyborze opuszczenia
próby, przed sprawdzeniem reklamy; rewarded continuation wznawia tę samą partię.

Samouczek korzysta z istniejącego zapisanego `tutorial_done`: kończy się po
pierwszym poprawnym ułożeniu figury. Nie ma już stałego wyłączenia emisji na
poziomach 1–3 ani przy przejściu z poziomu 3 do 4. Dwie wygrane poziomów 1 i 2
mogą więc uruchomić automatyczną przed poziomem 3, po ukończeniu samouczka.

Jeśli cache jest pusty lub SDK zgłosi błąd show, gra rusza od razu, licznik
zostaje zachowany, a kolejna okazja jest dopiero po następnym wyniku.
Późniejsze pobranie nie otwiera reklamy na planszy. Podwójne callbacki showed
lub dismissed nie zliczają drugiej emisji i nie uruchamiają dwóch prób.

Po faktycznym pokazaniu automatycznej lub rewarded licznik partii wraca do
zera. Liczy się SDK showed, także gdy rewarded zamknięto bez nagrody.
Nieudane show i samo pobranie niczego nie zerują. **Limity 4/8 dotyczą tylko
automatycznych** — rewarded nie zużywa tych limitów i nie jest przez nie
blokowana. Istniejąca przerwa 60 s między dobrowolnymi rewarded pozostaje
wyłącznie zasadą tego formatu; po dwóch nowych próbach nie blokuje automatycznej.
Neon Plus wyłącza wszystkie automatyczne we wszystkich trybach.

Nie dodano reklam przy starcie/wznowieniu, pauzie, sklepie ani przeciąganiu.
Nie zmieniono profilu reklam dla dzieci i dorosłych, UMP, bramki rodzicielskiej,
zakupów, monet, pomocników ani zapisów gry.

## Status i wynik testów

**Ustawienia → Status reklam** pokazuje osobno automatic/rewarded, partie,
„Próg czasu wyłączony”, stan AdMob, zużycie limitu sesji i dnia oraz dokładny
powód ostatniego pominięcia. „Kopiuj szczegóły” zawiera wersję i błędy SDK
z etapem, domeną, kodem i treścią. Stary powód „za mało czasu” jest usuwany
przy odczycie zapisu po aktualizacji. Liczniki są **lokalne dla tego urządzenia**;
nie dodano analityki serwerowej ani raportowania dla wszystkich graczy.

Uruchomiono Godot 4.6.3 na Linuxie, testy headless oraz rzeczywisty interfejs
OpenGL/Mesa/Xvfb. Test główny używa autentycznych ruchów poziomu 4 oraz
rzeczywistych kliknięć dostarczonych do silnika:

1. Pierwsza porażka → „Zagraj ponownie” → natychmiastowa nowa plansza, 1/2.
2. Druga szybka porażka → „Zagraj ponownie” → wywołanie gotowej automatycznej.
3. Kontrolowane SDK showed, potem dwa dismissed → dokładnie jedna nowa próba
   tego samego poziomu. Cała sekwencja dwóch kliknięć trwa mniej niż 60 s
   rzeczywistego czasu; wynik w milisekundach jest zapisany w logach.
4. Pusty cache → natychmiastowa plansza i zachowane 2/2; późniejsze pobranie nie
   pokazuje reklamy. Przy następnym wyniku ponowienie ma normalną szansę emisji.
5. Neon Plus + gotowy cache + zakończone próby → brak automatycznej.

Sprawdzono też zero sekund oraz dawne granice 59,99/60/119,99/120 s, brak
ukrytej zależności od świeżo pokazanej rewarded, ochronę samouczka, rzeczywisty
przebieg wygranych 1 → 2 → reklama → 3, limity czterech emisji w dwóch kolejnych
sesjach i blokadę dziewiątej danego dnia, osobne budżety rewarded, zapis/restart,
błąd show, powtórzone callbacki oraz regresje gry/Billing/nagród. Testy wykonano
również na skompilowanych skryptach wyjętych z końcowego AAB. Sprawdzono podpis,
manifest, jednostki Google, natywne moduły i zgodność 16 KB w końcowym APK.
Zrzuty interfejsu obejmują PL/EN, telefon 20:9 oraz profile tabletów 7″ i 10″.

**Test logiki przeszedł. Faktycznej emisji Google na Androidzie nie potwierdzono.**
SDK w testach daje kontrolowane callbacki przez rzeczywisty adapter GDScript;
nie jest to wyświetlona reklama Google. ADB nie wykrywa urządzeń, brak emulatora
i KVM. Zrzuty są prawdziwymi klatkami uruchomionego interfejsu, oznaczonymi
„TEST callbacków SDK • bez emisji Google”. Nie potwierdzono emisji produkcyjnej
ani przychodów.

Próba telefonu: w osobnym APK przejdź do poziomu 4 i sprawdź w Statusie reklam,
czy automatic jest gotowa. Przy początkowym liczniku 0 przegrywaj dwa razy,
za każdym razem wybierając „Zagraj ponownie”. Za drugim razem powinna otworzyć
się reklama demonstracyjna Google; zamknięcie ma uruchomić poziom raz. Jeśli
nie: **Ustawienia → Status reklam → Kopiuj szczegóły** i prześlij raport.
Wcześniejsze partie i pokazane rewarded wpływają na widoczne liczniki.

## Źródła i aktualizacja właściciela

Gałąź `automatic-2.0.4`, punkt startowy `auto-retry-2.0.3` / `e699985`.
Przed pracą sprawdzono wszystkie zdalne gałęzie i lokalne zmiany — nie było
nowszych poprawek. Wersja **2.0.4**, `versionCode=17` po ostatnim znanym 16.
AAB zachowuje `com.neonblockmaster.puzzle`, produkcyjne ID reklam i publiczny
klucz Billing. Jest przygotowany do lokalnego podpisania i testów wewnętrznych.

`neon-block-master-2.0.4-automatic-windows-signing.zip` → rozpakuj →
`podpisz.cmd` → dotychczasowy klucz →
`wynik/neon-block-master-2.0.4-play-signed.aab`.
Nie twórz nowego klucza i nie wysyłaj hasła/pliku p12 na GitHub ani czat.
Paczka nie zawiera prywatnego klucza ani hasła. Niczego nie opublikowano
na produkcji Google Play.
