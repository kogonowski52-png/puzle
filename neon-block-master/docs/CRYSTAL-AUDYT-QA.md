# Crystal Edition 2.2.0 — audyt wizualny i monetyzacji

## Porównanie z czterema ilustracjami referencyjnymi

Ocena opiera się na porównaniu referencji użytkownika ze zrzutami uruchomionej wersji 2.2.0 i kompilacji QA. Po publikacji wydania testowego wszystkie zrzuty będą dostępne w archiwum `crystal-qa-zrzuty.zip`.

| Ekran | Charakter referencji | Ustalenie z uruchomionej gry 2.2.0 | Zmiana w QA i pozostała różnica |
|---|---|---|---|
| Menu | Kryształowe figury stanowią główną scenę. Złoty przycisk Graj ma najwyższą hierarchię. Tryby mają osobne motywy graficzne. | Główna ilustracja i akcja były czytelne. Cztery kafle miały identyczny tekstowy charakter. | Dodałem osobne ilustracje mapy, klocków, kalendarza i skrzyni w interaktywnych kaflach oraz klejnot przy wejściu do gry. Nadal mniej oprawy ornamentalnej wokół przycisków niż w referencji. Zrzut 01. |
| Plansza | Objętościowe kryształy, metalowa rama, wspólna taca trzech figur, licznik i dostępne podczas gry narzędzia. | Klocki miały fasety. Obrzeże i trzy niezależne gniazda wyglądały jak zwykłe kontrolki, a pierwszy poziom zawiera niewiele klocków celowo. | Rama z fazowanymi narożnikami, metalowymi łączeniami i nitami. Jedna taca z przegrodami wykonanymi w geometrii interfejsu. Korona przy wyniku i zegar w Time Attack. Stan w trakcie partii pokazuje rzeczywiste klocki po legalnych ruchach. Referencja ma więcej ozdobnych narzędzi na stałe; gra zachowuje jeden dostęp do całego panelu. Zrzuty 04, 20, 22, 23 i 35. |
| Mapa | Świecąca kręta trasa, platformy poziomów, gwiazdki, nagrody i blokady świata. | Przewijanie światów i gwiazdki działały. Węzły były płaskimi przyciskami na cienkiej łamanej. | Każdy punkt ma osobną przestrzenną platformę z kryształu, większy obszar dotyku i numer. Trasa ma krzywiznę, zablokowane punkty są przygaszone, aktywny opisany „Graj”. W grze istnieje jedna ilustracja świata używana na różnych stronach, bez osobnej rzeźby krajobrazu dla każdego świata. Zrzuty 02–03. |
| Sklep | Duża oferta otwarcia, obraz przedmiotu na każdej karcie, oferty walutowe w siatce, wyraźna cena. | Opis i stan Billing były poprawnie widoczne. Produkty opierały się na tekście i prostych podglądach. | Korona Neon Plus i szkatuła pomocy, pięć osobnych ilustracji nowych produktów, trzy pakiety walutowe na wspólnej półce. Niedostępne oferty nie uruchamiają transakcji. Katalog przewija się pionowo na telefonie, a stan cen jest wiążący dopiero po odpowiedzi Play. Zrzuty 06–10, 24–26. |

Ilustracje referencyjne określają oczekiwany poziom oprawy. Zasoby UI są oryginalnymi ilustracjami Crystal Edition. Dla tej kompilacji zweryfikowano rozdzielczości 720 × 1280, 1080 × 2400 i 1600 × 2560 w rendererze Godot. Pomiar płynności i ocena wielkości celów dotyku na rzeczywistych urządzeniach pozostają otwarte.

## Katalog Google Play

Ceny w tabeli to **proponowane ceny brutto w PLN do ustawienia w Play Console**. Pierwsze trzy pochodzą z wcześniejszych propozycji projektu. Pozostałe pięć przyjąłem na potrzeby audytu. Brak dostępu do katalogu właściciela uniemożliwił potwierdzenie cen aktywnych, dostępności krajowej i konfiguracji podatków. Gra wyświetla `formattedPrice` bieżącej oferty jednorazowej otrzymanej z Play. Wartości ze zrzutów oznaczonych jako kontrolowane zdarzenia są wartościami testowymi.

| ID | Nazwa PL / EN | Typ i proponowana cena | Zawartość | Opis PL / EN |
|---|---|---|---|---|
| `neon_plus` | Neon Plus / Neon Plus | Istniejący trwały · 14,99 zł | Galaxy, Nova, wyłączenie automatycznych reklam | Odblokuj motyw Galaxy oraz efekt Nova. Dobrowolne reklamy z nagrodą pozostają dostępne. / Unlock Galaxy and Nova. Optional rewarded ads remain available. |
| `rescue_pack_10_20` | Pakiet ratunkowy / Rescue Pack | Istniejący zużywalny · 6,99 zł | 10 młotków, 20 zmian | Usuń przeszkodę młotkiem lub wymień zestaw figur. / Clear obstacles with a hammer or refresh your pieces. |
| `tactical_pack_5_3` | Pakiet taktyczny / Tactical Pack | Istniejący zużywalny · 4,99 zł | 5 obrotów, 3 cofnięcia | Zmień orientację figury lub cofnij poprzedni ruch. / Rotate a piece or undo your previous move. |
| `starter_pack` | Pakiet startowy / Starter Pack | Nowy trwały · 9,99 zł | Motyw Szafir | Odblokuj na stałe kryształowy motyw Szafir. / Permanently unlock the Sapphire theme. |
| `crystals_500` | 500 kryształów / 500 Crystals | Nowy zużywalny · 6,99 zł | 500 kryształów | Dodaj 500 kryształów do zakupu motywów kosmetycznych. / Add 500 crystals for cosmetic themes. |
| `crystals_1200` | 1 200 kryształów / 1,200 Crystals | Nowy zużywalny · 14,99 zł | 1 200 kryształów | Dodaj 1 200 kryształów do zakupu motywów kosmetycznych. / Add 1,200 crystals for cosmetic themes. |
| `crystals_3500` | 3 500 kryształów / 3,500 Crystals | Nowy zużywalny · 34,99 zł | 3 500 kryształów | Dodaj 3 500 kryształów do zakupu motywów kosmetycznych. / Add 3,500 crystals for cosmetic themes. |
| `seasonal_premium_pack` | Pakiet Przesilenia / Solstice Pack | Nowy trwały · 12,99 zł | Motyw Przesilenie | Odblokuj na stałe motyw Przesilenie. / Permanently unlock the Solstice theme. |

Pięć nowych ikon w PNG ma 512 × 512 px i nazwy zgodne z identyfikatorami. [Ikony w repozytorium](../store/products/crystal/)

## Inwentarz reklam

Wspólne wymagania reklam z nagrodą obejmują dostępną jednostkę, połączenie/odpowiedź SDK, uprawnienie UMP w wersji wewnętrznej i produkcyjnej, brak innej reklamy lub gestu, 60 s przerwy oraz potwierdzenie **earned** przed lokalnym zapisem. Gra pozostaje dostępna przy braku reklamy. UMP rozpatrywane jest według profilu rodziny. Zamknięcie lub błąd bez earned nie powodują wypłaty.

| Miejsce i format | Kiedy | Nagroda / skutek | Limit szczegółowy |
|---|---|---|---|
| Przejście po wygranej kampanii · automatyczna | Gracz wybiera następny poziom po rozliczeniu wyniku, reklama jest gotowa. | Przejście do poziomu po zamknięciu. | 3 zakończone partie i 90 s aktywnej gry, najwyżej 2/sesję i 4/dzień. |
| Bezpłatny restart po porażce w kampanii · automatyczna | Po decyzji o porzuceniu zakończonej próby. | Nowa próba. | Wspólny budżet automatyczny. |
| Ponowna gra Classic lub Time Attack · automatyczna | Po zakończeniu i użyciu przycisku „Jeszcze raz”. | Nowa partia. | Wspólny budżet automatyczny. |
| Kampania, ekran porażki · ratunek | Zablokowana próba, pierwszy dostępny ratunek, gra pokazuje obszar/figurę. | Pasująca figura i 3 ruchy, ewentualne wyczyszczenie oznaczonego 3 × 3. | Raz na próbę. |
| Kampania, ekran porażki · restart z młotkiem | Ratunek bieżącej próby wykorzystany, użytkownik wybiera oznaczoną opcję. | Nowa próba poziomu z 1 młotkiem tej próby. | Raz dla źródłowej próby. |
| Wynik Classic lub Time Attack · druga szansa | Porażka przed upływem czasu w Time Attack, z funkcją ratunku dostępną w tej partii. | Usunięcie środkowych 4 rzędów. | Raz na rozgrywkę. |
| Wynik Classic lub Time Attack · monety za rekord | Istnieje nierozliczony bonus wyniku. | Ponownie dokładna liczba wcześniej zdobytych monet rekordu. | Jednorazowe rozliczenie bonusa wyniku. |
| Daily i wynik Daily · podwojenie | Po zdobyciu pierwszej dziennej nagrody. Oba ekrany używają tego samego identyfikatora dziennego. | +80 monet. | Raz na kwalifikującą się datę. |
| Misje i nagrody · skrzynia | Skrzynia dla bieżącej daty jest nieodebrana. | +25 monet. | Raz na lokalny dzień. |
| Pomocnicy · pakiet ratunkowy | Jest miejsce na pakiet w plecaku. | +1 młotek i +2 zmiany. | Limit plecaka i wspólna przerwa. |
| Panel taktyczny · doładowanie | W kontekście wybranej użytecznej funkcji i konkretnej próby. | Jeden z czterech przedmiotów: obrót, cofnięcie, młotek albo zmiana. | Wspólny limit 2 doładowań na próbę. |
| Neon Lab · PLASMA | Motyw pozostaje zablokowany. | +1 ładunek. Trzy ładunki odblokowują motyw. Możliwy zakup za monety. | Najwyżej 3 ładunki łącznie. |

Automatyczne reklamy są wyłączone w samouczku, Daily, w aktywnej partii i przy własności Neon Plus. Licznik aktywności pomija pauzę, czas w tle i reklamę. Potwierdzona pełnoekranowa reklama resetuje wspólny próg liczby partii i czasu. Wersja QA udostępnia w internecie tylko demonstracyjne jednostki reklamowe Google, przy zachowaniu App ID właściciela w AAB do konfiguracji UMP.

## Weryfikacja zgodności

| Obszar | Zweryfikowany wynik | Warunek przed publikacją produkcyjną |
|---|---|---|
| AdMob i Families | Kod żąda reklam z limitem G, trybem child-directed i under-age oraz parametrem NPA. Usunięcia uprawnień reklamowych sprawdza walidator manifestu. Kod i testy obejmują zliczanie, warunki naturalnych przerw, nagrodę po earned oraz brak nagrody po błędzie. | Potwierdzić na aktualnej liście dokładne wersje SDK i akceptowalność ustawień Families dla grup wiekowych w deklaracji Play. Zweryfikować Data safety, publiczną politykę i app-ads.txt. Zobacz [Families](https://support.google.com/googleplay/android-developer/answer/12955712), [reklamy pełnoekranowe](https://support.google.com/admob/answer/6201362), [dane SDK](https://developers.google.com/admob/android/privacy/play-data-disclosure). |
| UMP | Porównano natywny mostek z przykładem Google. Produkcja i AAB wewnętrzny wykonują aktualizację UMP. Kod wymaga `canRequestAds()`, utrzymuje reklamy wyłączone przy nierozwiązanym wymogu, pokazuje wejście do opcji prywatności na żądanie UMP, a po zamknięciu ponawia ocenę i odrzuca zbuforowane reklamy. APK demonstracyjny używa uproszczonej ścieżki, więc nie dowodzi działania UMP właściciela. | Na telefonie sprawdzić konfigurację wiadomości właściciela i scenariusze geograficzne. Obecny rodzinny przepływ nie wymusza formularza zgody dla dorosłych. [Przykład Google UMP](https://github.com/googleads/googleads-mobile-android-examples/blob/main/java/admob/InterstitialExample/app/src/main/java/com/google/android/gms/example/interstitialexample/GoogleMobileAdsConsentManager.java) |
| Billing 8 i bezpieczeństwo | Jednorazowy katalog, bramka rodzica, aplikacja sprawdza podpis, pakiet, ilość i dozwolony produkt. Nie wypłaca zakupu `PENDING`. Zapis trwały poprzedza `consume` lub `acknowledge`. Pokryto wyceny z katalogu, odtwarzanie uprawnień, błąd, powtórzenie i anulowanie. | Zakupy testowe na wewnętrznej ścieżce Play z kontem testera licencji. Lokalny rejestr nie zastępuje walidacji serwerowej i Real-time Developer Notifications. Skonsumowany bilans nie odtwarza się po wyczyszczeniu urządzenia. Sprawdzić obowiązujące okno wersji Billing bezpośrednio w Play Console. [Przykłady Billing](https://github.com/android/snippets/tree/main/playbilling), [wycofywanie wersji](https://developer.android.com/google/play/billing/deprecation-faq) |
| Wymogi techniczne Play | Kandydat wewnętrzny używa produkcyjnego identyfikatora, kodu 20, target API 36, minimum 24 i ARM64. Walidator sprawdza format AAB, klasy SDK, manifest i segmenty ELF w 16 KiB. | Potwierdzić bieżące wymagania target API, uprawnienia konta, stan podpisu i raport z testowania wstępnego. [Docelowe API](https://support.google.com/googleplay/android-developer/answer/11926878), [strony 16 KiB](https://developer.android.com/guide/practices/page-sizes) |

Bezpośrednie odczyty dokumentacji z domen Google kończyły się blokadą HTTP 403 na proxy. Dostępne przykłady Google z GitHub sprawdzono w audycie. Konto Play Console i fizyczne urządzenie nie były dostępne do zweryfikowania statusu publikacji, prawdziwego UMP, emisji i checkoutu. Klatki kontrolowane przedstawiają działający interfejs gry z odpowiedziami testowymi. Formularz UMP i ekran płatności należą do natywnych usług Google, więc ich działania trzeba sprawdzić na telefonie.

## Próba na telefonie

1. **APK** na Androidzie 7+ ARM64 sprawdza się do instalacji obok gry Play, sterowania, wydajności i reklam demonstracyjnych. Zakupy APK pozostają wyłączone. Sprawdź najpierw działanie offline, następnie reklamy Google: zamknij reklamę bez nagrody, odbierz jedną nagrodę po ukończeniu, sprawdź zapis po restarcie i osobno sprawdź limit reklam pełnoekranowych.
2. **AAB** podpisz z paczki Windows dotychczasowym kluczem upload i skieruj do testów wewnętrznych Play. Uzupełnij produkty jednorazowe, dodaj testerów licencji i zainstaluj przez zaproszenie z Play. Przetestuj aktualizację na telefonie z dotychczasowym zapisem, UMP, dostępność cen, bramkę rodzica, płatność oczekującą, anulowanie, zakup testowy, ponowienie pakietu po konsumpcji i przywrócenie trwałych produktów po ponownej instalacji.
3. Zapisz model telefonu, wersję Androida, kod wersji gry i wynik każdego przypadku. Nie udostępniaj tokenów zakupów, kodów logowania ani klucza. Ten etap kończy się na wewnętrznym torze testów Google Play.
