# Monetyzacja 2.0.2 / kod 15 — wynik i zakres testów

Pierwszy plik: **neon-block-master-2.0.2-monetization-test.apk**.
Aktualizuje aplikację „2 Test” (`com.neonblockmaster.puzzle.preview`) i instaluje
się obok gry sklepowej, bez ruszania jej danych. Ma oficjalne jednostki testowe
Google, osobny zapis i wyłączone zakupy. Prawdziwe zakupy sprawdzaj w wersji
zainstalowanej z testów wewnętrznych Play, nie w tym osobnym pakiecie.

## Wspólna częstotliwość

Wszystkie limity są w **scripts/ad_policy.gd → LIMITS**:

| Warunek | Wartość |
|---|---:|
| Zakończone partie od ostatniej reklamy pełnoekranowej | 3 |
| Aktywna rozgrywka od ostatniej reklamy pełnoekranowej | 300 sekund |
| Automatyczne w jednej sesji procesu aplikacji | maks. 2 |
| Automatyczne w lokalnym dniu urządzenia | maks. 4 |
| Początkowe poziomy kampanii bez automatycznych | 1–3 |
| Dotychczasowa przerwa między dobrowolnymi reklamami | 60 sekund |

**Wymagane są jednocześnie liczba partii i czas.** Classic, Time Attack, Daily
i kampania używają tego samego licznika. Zakończenie tej samej partii nie
nabija wielokrotnie jednego okna częstotliwości. Po nowej reklamie z nagrodą
kontynuowana partia może ponownie zakończyć się w nowym oknie.

Jedynym automatycznym miejscem emisji jest kliknięcie **Dalej po zwycięskim
wyniku kampanii**. Nie wyświetlam automatycznej przy darmowym restarcie po
porażce, w sklepie, przy starcie aplikacji ani po odmowie bonusu Daily.
Zwycięstwo samo w sobie nie uruchamia reklamy, dopóki gracz nie przejdzie dalej.
Także przejście z poziomu 3 do 4 pozostaje wolne od reklamy. Poza kampanią czas,
partie i dobrowolne reklamy wpływają na ten sam wspólny budżet, ale nie dodano
innych automatycznych wyzwalaczy.

Czas rośnie wyłącznie na aktywnej, nieukończonej planszy na pierwszym planie.
Nie liczy się pauza, tło, sklep, płatność, wynik, ekran ratunku, reklama ani
oczekiwanie na wybór obszaru młotka na już przegranej planszy. Time Attack
liczy najwyżej faktycznie pozostały czas. Każde potwierdzone przez SDK pokazanie
reklamy z nagrodą — także zamkniętej bez earned — zeruje oba progi do następnej
automatycznej. Sama próba pobierania lub błąd wyświetlenia ich nie zerują.

SDK pobiera obie reklamy z wyprzedzeniem po inicjalizacji i odświeża je po użyciu.
Jeżeli przy przejściu reklama nie jest gotowa, nowy poziom startuje od razu.
Załadowanie jej później **nie wywołuje reklamy na tej nowej planszy**. Gotowa
reklama może zostać użyta dopiero przy kolejnej prawidłowej okazji.

Sesja to bieżący proces aplikacji: pauza i powrót z tła nie zerują limitu 2.
Dzienny licznik oraz czas i partie są zapisywane. Przed wywołaniem SDK
zapisywana jest rezerwacja dziennego miejsca. Jeżeli aplikacja zostanie zabita
przed potwierdzeniem, niepewna rezerwacja pozostaje w budżecie, więc restart
nie omija limitu 4. Błąd wyświetlenia zwalnia nieużytą rezerwację; potwierdzone
wyświetlenie zmienia ją w dzienny licznik emisji. Niepewna próba może zmniejszyć
liczbę dostępnych emisji danego dnia — jest pokazywana osobno w diagnostyce.
Daty są lokalne, bez serwera czasu; cofnięcie zegara nie otwiera nowego budżetu.

Neon Plus i zachowane starsze uprawnienie ad_free wyłączają wszystkie
automatyczne. Produkcyjny Android czeka też na pierwsze rozstrzygnięcie
uprawnień przez Play, by świeża instalacja właściciela Neon Plus nie dostała
reklamy podczas trwającego sprawdzania. Błąd sieci nie odbiera zapisanego Plus.
Dobrowolne reklamy pozostają opcjonalne.

## Daily, porażki i zakupy

Pierwsze ukończenie Daily daje **80 monet offline**, niezależnie od SDK.
Osobny rekord może dać 10 monet. Oferta jasno pokazuje **„+80 monet · Daily
80 → 160”**: podwaja nagrodę wyzwania, nie pieniądze za rekord. Jest jedna na
datę Daily, dostępna także na ekranie Daily po ponownym uruchomieniu aplikacji.
Przyznanie wymaga earned SDK oraz właściwego identyfikatora wcześniej przyjętej
oferty. Duplikat, stare żądanie i ponowne odtworzenie gry nie dopisują monet.
Przyjęta reklama może zakończyć się po północy bez utraty nagrody. Oferta z
poprzedniej daty nie jest ponownie otwierana do oglądania. Starsze Daily sprzed
tej funkcji nie tworzą drugiej, retroaktywnej wypłaty.

Na porażce nadal jest darmowy restart i jedna kontekstowa reklama: kontynuacja
albo nowa próba z młotkiem po wykorzystaniu kontynuacji. Dodano osobny przycisk
użycia już posiadanego młotka. Najpierw może wykorzystać niewydany bonus próby;
w innym przypadku zużywa jeden młotek z plecaka. Gracz wybiera obszar 3×3.
Przy zerowym budżecie wraca przynajmniej jeden ruch; jeśli zabrakło wszystkich
legalnych figur, wraca pasujący zestaw, zamiast martwej planszy. Nie pobiera się
za to reklamy i nie zużywa prawa do reklamowej kontynuacji. Wydanie młotka,
plansza i wznowienie zapisują się razem. Daily zachowuje dotychczasową zasadę
bez pomocników. Classic/Time Attack pozwalają użyć własnych pomocników przy
braku ruchów oraz młotka na wyniku, jeśli nie upłynął czas.

Sklep zachowuje **neon_plus** (Galaxy i Nova, wyłączenie automatycznych),
**rescue_pack_10_20** (10 młotków i 20 zmian), podgląd, ceny z katalogu Play,
ekran rodzica i przywrócenie Neon Plus. Nie ma fikcyjnej ceny awaryjnej.
Anulowanie i pending nie przyznają przedmiotów. Zweryfikowany zakup zapisuje
paragon i przedmioty przed consume/ack; wznowiona lub ponowiona płatność nie
dubluje dostawy. Weryfikacja pozostaje po stronie klienta, z podpisem Play;
nie dodano serwera weryfikacji ani synchronizacji zużywalnego plecaka.

## Pomiary: co jest lokalne, a co globalne

**Diagnostyka testera → Kopiuj szczegóły** pokazuje lokalne, zapisane liczniki
SDK pokazania dla automatycznej, ratunku, startu z młotkiem, Daily i pakietu.
Oddzielnie są wypłaty Daily i istniejące liczniki obu ratunków.

Dla automatycznej zapisuje się powiązanie z następną partią. Pierwsze legalne
ułożenie figury lub użycie młotka zalicza „first move” raz, także po wznowieniu.
Rozpoczęcie innej partii bez tego ruchu zalicza „left without move”. Jeśli nie
wiadomo jeszcze, czy gracz wróci, raport pozostawia „unresolved”, zamiast
wymyślać porzucenie. To nie jest metryka utrzymania całej populacji.

| Źródło | Faktycznie dostępny zakres |
|---|---|
| Lokalny raport gry | Ten zapis urządzenia od aktualizacji, bez własnego serwera i wysyłania danych. APK testowy i Play mają osobne zapisy. |
| AdMob właściciela | Zbiorcze raporty żądań, emisji i przychodów według aplikacji/jednostek, o ile Google faktycznie obsługuje reklamy. Nie pobierano tu danych konta. |
| Play Console właściciela | Rzeczywiste zamówienia/przychody produktów i dane sklepu. Nie wykonano tu rzeczywistej płatności. |

Automatyczna ma własną istniejącą jednostkę interstitial. Ratunek, start
z młotkiem i Daily korzystają ze wspólnej istniejącej jednostki rewarded.
**AdMob nie rozdziela tych trzech kontekstów według naszych lokalnych nazw.**
Nie dodano globalnej analityki: rozkładu tych kontekstów i pierwszego ruchu
nie można zsumować dla wszystkich graczy z samych lokalnych plików. Pokazanie
SDK jest lokalnym potwierdzeniem prezentacji, a nie obietnicą płatnej emisji.

## Wynik wykonanych prób

Godot 4.6.3 / Linux / OpenGL Mesa: pełny interfejs i kontrolowane zdarzenia SDK.
Przeszły progi 3 i 300 s, ochrona poziomów 1–3, 2/sesję i rzeczywista sekwencja
4 potwierdzeń SDK/dzień przez restarty procesu, niepewna rezerwacja, nowy dzień,
cofnięcie daty, Neon Plus, przerwana płatność i restore. Sprawdzono brak gotowej
reklamy, późniejsze załadowanie bez emisji na planszy, błąd show, zamknięcie,
reset po rewarded bez earned, pierwszy ruch i brak ruchu po automatycznej.

Przeszły też offline Daily, anulowanie wideo, dokładnie +80 po earned,
duplikat, wznowienie, zmiana daty oraz własny młotek przy wyczerpaniu figur.
Pozostałe testy gry, dziesięciu poziomów, zapisów i zakupów przeszły.
Zrzuty są klatkami uruchomionego silnika; stany z kontrolowanym SDK i
przyspieszonym zegarem są oznaczone jako test bez emisji Google.

**Prawdziwej reklamy testowej Google ani płatności na Androidzie nie
potwierdzono. ADB nie wykrywa telefonu i nie ma dostępnego emulatora z usługami
Google.** Oficjalne jednostki testowe są w APK; produkcyjne ID i publiczny klucz
Play są oddzielnie w AAB. Zachowano child-directed, under-age, G, npa=1, UMP
i ograniczenia uprawnień. Nie publikowano na produkcji.

## Krótki test na telefonie

W APK testowym ukończ co najmniej 3 partie i spędź łącznie 5 minut na aktywnych
planszach. Na wygranym poziomie 4 lub wyższym wybierz Dalej. Brak reklamy ma
od razu otworzyć poziom; jej późniejsze pobranie nie może przerwać gry.
Po Daily wybierz +80 i sprawdź jedną wypłatę, także po ponownym uruchomieniu.
Przy błędzie lub do porównania liczników prześlij **Ustawienia → Diagnostyka
testera → Kopiuj szczegóły**.

Prawdziwy Neon Plus, cenę i płatność sprawdzaj w testach wewnętrznych Play
z kontem testera licencji. Paczkę
**neon-block-master-2.0.2-monetization-windows-signing.zip** rozpakuj na Windows,
uruchom podpisz.cmd i użyj dotychczasowego klucza. Do tej samej aplikacji
`com.neonblockmaster.puzzle` prześlij podpisany wynik
`wynik/neon-block-master-2.0.2-play-signed.aab` (kod 15). Nie wysyłaj unsigned.
Klucza prywatnego i hasła nie ma w repozytorium.

Testy: `bash tools/test.sh`. Limity: `scripts/ad_policy.gd`.
Test interfejsu: `tests/gui_monetization.gd`.
