# Neon Block Master 2.1.0 / kod 18 — końcowy zestaw zmian

**Zainstaluj `neon-block-master-2.1.0-tactics-test.apk`.** To jeden APK
z nowymi boosterami i wcześniejszymi reklamami automatycznymi: 2 zakończone
partie, próg czasu 0, limity 4/sesję i 8/dzień. Zachowano ochronę faktycznego
samouczka, Neon Plus, UMP i ograniczony profil reklam dla dzieci i dorosłych.

APK ma oficjalne jednostki demonstracyjne Google, osobny identyfikator
`com.neonblockmaster.puzzle.preview` i zapis. Aktualizuje wcześniejszą
aplikację „2 Test”, instaluje się obok gry Play i nie usuwa jej postępu.
Nie odinstalowuj gry sklepowej. Wersja 2.1.0 jest w menu APK i diagnostyce.
Płatności są celowo niedostępne w tym oddzielnym pakiecie — produkty należą
do właściwej aplikacji Play. Do testu zakupów użyj AAB z paczki Windows poniżej.

## Obrót i cofnięcie

Na planszy wybierz **Boostery**. Panel ma Młotek, Zmianę, Obrót i Cofnij ruch
z ilością i opisem. Główna akcja posiadanego przydatnego przedmiotu to **Użyj**.
Daily zachowuje dotychczasowe zasady bez pomocników; Cofnięcie jest dodatkowo
wyłączone w Time Attack. Zmiana pozostaje w Classic i Time Attack.

**Obrót:** wybierz Użyj przy Obrocie, następnie figurę z tacki z turkusowym
obrysem. Zobaczysz stan przed i po 90°. Potwierdzenie zużywa jedną sztukę;
Anuluj, Wstecz, wyjście z aplikacji przed potwierdzeniem lub wskazanie
symetrycznej figury nie zużywają przedmiotu. Jeden darmowy obrót jest
przyznawany raz na zapis, także przy migracji istniejącego gracza.

**Cofnij ruch:** przywraca poprzednią planszę, tackę, wynik, combo, cele,
liczbę ruchów/linie, generator losowy i kolejność kolejnych figur. Działa
również po równoczesnym skasowaniu rzędu i kolumny oraz dobraniu trzech figur.
Dostępne w kampanii i Classic, przed rozliczeniem wyniku. Na wygranej kampanii
można najpierw wybrać Cofnij/Boostery; Dopiero Dalej lub „Zatwierdź i wróć do
menu” przyznaje ukończenie, monety i motyw. Po zatwierdzeniu cofnięcie jest
niedostępne, więc nie da się wielokrotnie odebrać nagrody.

Inne narzędzia — obrót, młotek, zmiana i ratunek — zamykają dotychczasową
historię cofania. Następne poprawne ułożenie tworzy nową. Cofnięcie nie zwraca
wcześniej zużytych narzędzi ani przyznanych reklamowych doładowań. Posiadane
młotki i bonusowy młotek bieżącej próby pozostają rozliczane osobno.

## Dobrowolne doładowania

Gdy brakuje użytecznego przedmiotu, wybierz go w panelu. Na dole jest tylko
**jedna** konkretna oferta, np. „▶ Obejrzyj reklamę · odbierz 1 cofnięcie”.
Posiadane przedmioty mają Użyj; nie zachęcamy do reklamy zamiast ich użycia.
Po earned reward dostajesz **jedną sztukę do plecaka** — bez automatycznego
zastosowania. Sam wybierasz moment użycia.

Limit: **2 doładowania na próbę**, wspólnie dla młotka, zmiany, obrotu i cofnięcia
(`scripts/booster_rules.gd → LIMITS`). Limit i identyfikatory nagród są zapisane
w partii. Cofnięcie, podwójny callback i ponowne uruchomienie nie cofają limitu
ani nie dopisują drugiej nagrody. Zamknięcie bez earned/błąd nie daje przedmiotu.
Panel i reklama wstrzymują zegar rozgrywki; podczas reklamy wyciszane jest audio
gry. Powrót prowadzi do tej samej planszy. Przycisk powrotu nie wymaga reklamy.

Wybranie „Wybierz” zmienia przedmiot aktywnej oferty, nie rozpoczyna filmu.
Przy braku internetu można natychmiast wrócić; retry umożliwia ponowne pobranie.
Zachowano kontekstowe ratunki na porażce i podwojenie Daily. Stary ekran plecaka
w sklepie nie oferuje dodatkowego filmu omijającego limit partii; nadal można
kupić 1 młotek + 2 zmiany za 90 monet. Pokazana rewarded zeruje licznik do
następnej automatycznej, ale nie zużywa automatycznych limitów 4/8.

## Trzy produkty i konfiguracja Play

Neon Plus: dotychczasowy `neon_plus`, jednorazowy na stałe. Podgląd Galaxy/Nova,
wyłączenie automatycznych i przywracanie zakupu zachowane.

Pakiet ratunkowy: dotychczasowy **`rescue_pack_10_20`**, dokładnie 10 młotków
+ 20 zmian. Nie zmieniono zawartości ani stanu już kupionych pakietów.

Nowy produkt do ręcznego utworzenia w **Play Console → Zarabianie → Produkty
→ Produkty jednorazowe → Utwórz produkt**:

| Pole | Wartość do wklejenia |
|---|---|
| Identyfikator produktu | `tactical_pack_5_3` |
| Typ | Produkt jednorazowy INAPP; zużywalny, można kupować ponownie; bez subskrypcji i wypożyczenia |
| Polska nazwa | Pakiet taktyczny |
| Polski opis | 5 obrotów i 3 cofnięcia ruchu do Neon Block Master. Obracaj wybrane figury o 90° i cofaj ostatnie ułożenie przed rozliczeniem wyniku. Przedmioty trafiają do plecaka i są zużywane po wybraniu przez gracza. |
| Identyfikator opcji zakupu | `standard` — zwykły zakup jednorazowy |
| Proponowana cena w Polsce | 4,99 zł |

Aktywuj produkt i opcję zakupu w regionach testera. Ikona PNG 512×512 jest
w paczce: **`tactical-pack-icon-512.png`**. Cena 4,99 zł jest propozycją do
Console, a nie zaszytą w grze ceną. Gra wyświetla wyłącznie sformatowaną cenę
z Google Play. Jeśli oferta nie wróci, **przycisku zakupu pakietu taktycznego
nie ma**; zamiast niego jest informacja o niedostępnej ofercie. Płatność
wymaga istniejącego ekranu rodzica. Native Billing sprawdza podpis, produkt,
pakiet aplikacji, ilość i stan PURCHASED; dopiero po trwałym zapisie 5/3
potwierdza/zużywa zakup. Płatność oczekująca, anulowana lub przerwana nie daje
przedmiotów. Powtórzony receipt po restarcie nie dubluje pakietu.

## Test zakupów przez ścieżkę wewnętrzną

1. Utwórz powyższy produkt i aktywną zwykłą opcję zakupu. Nie zmieniaj IDs
   `neon_plus` ani `rescue_pack_10_20`.
2. Pobierz `neon-block-master-2.1.0-tactics-windows-signing.zip`, rozpakuj
   wszystko i uruchom `podpisz.cmd`. Użyj **dotychczasowego** lokalnego klucza
   `C:\Users\PC\NeonBlockMaster-Signing\neon-upload.p12`. Nie twórz nowego.
3. Prześlij `wynik/neon-block-master-2.1.0-play-signed.aab` do **testów
   wewnętrznych** tej samej gry `com.neonblockmaster.puzzle`. Kod 18 jest
   wyższy od ostatniego znanego 17. Zostaw produkcję bez publikacji.
4. Dodaj konto Google do testerów tej ścieżki **i testerów licencji** konta
   deweloperskiego. Na telefonie zaakceptuj link testu i zainstaluj/aktualizuj
   grę **z Google Play**, na tym samym koncie.
5. Otwórz Sklep → Premium i przewiń do Pakietu taktycznego. Sprawdź cenę Play,
   przejdź ekran rodzica. W oknie Google wybierz metodę testową **zawsze
   zatwierdzającą**; przed potwierdzeniem upewnij się, że jest to płatność testowa.
6. Sprawdź wzrost o 5 obrotów i 3 cofnięcia, zamknij i uruchom ponownie grę.
   Pakiet ma zostać, a ponowione zdarzenie nie może dopisać go ponownie.
   Przetestuj anulowanie i metodę odrzucającą — bez zmiany stanu przedmiotów.
7. Sprawdź Neon Plus/Przywróć, następnie Pakiet ratunkowy 10/20. Zużyte
   pakiety bez serwera nie są ponownie przyznawane po usunięciu danych gry.

Nie usuwaj danych gry ani prywatnego klucza. Klucza i hasła nie ma w ZIP
ani repozytorium. AAB ma produkcyjne identyfikatory reklam, APK preview — testowe.

## Wynik weryfikacji i diagnostyka

Testy uruchomiono na Linuxie: Godot 4.6.3 headless i prawdziwy interfejs
OpenGL/Mesa/Xvfb, dotyk/kliknięcia przez silnik. Sprawdzono m.in. symetrię,
anulowanie i zatwierdzenie obrotu, wszystkie 10 rzeczywistych celów kampanii
podczas cofania, rząd+kolumnę, dobieranie figur/RNG, brak powielania monet,
rollback przy błędzie dysku, odmowę cofnięcia rozliczonego wyniku, migrację
starych zapisów, rewarded close/offline/duplicate earned, limit 2 po restarcie,
wyciszenie/pauzę, nowy checkout, anulowanie/pending/rozłączenie, dokładną
zawartość 5/3 po restarcie i ukrycie brakującego produktu. Przeszła regresja
reklam automatycznych co 2 szybkie porażki, próg 0, limity 4/8 i Neon Plus.

Natywny Billing przebudowano przeciw rzeczywistym API Android/Godot/Billing 8.
Testy podpisów RSA i finalnych skompilowanych zasobów gry są w paczce logów.
APK/AAB sprawdzono pod kątem manifestu, podpisu APK, konfiguracji, modułów,
16 KB i identyczności skompilowanych skryptów gry między wariantami.
Zrzuty: panel, obrót, nagroda przed użyciem, sklep, rodzic oraz PL/EN,
telefon 20:9 i profile tabletów 7″/10″.

**Nie potwierdzono rzeczywistej emisji Google ani transakcji Google Play na
Androidzie.** Brak podłączonego urządzenia/emulatora i usług Google w tym
środowisku. Testy używają kontrolowanych callbacków prawdziwego adaptera
GDScript i testowego katalogu Billing. Zrzuty z cenami są jawnie opisane jako
**test katalogu, bez płatności**; osobny zrzut pokazuje rzeczywisty stan pulpitu
bez dostępnego katalogu Play. Nie udajemy zakupów ani emisji produkcyjnej.

Ustawienia → Diagnostyka testera → Kopiuj szczegóły: oddzielne lokalne liczniki
ofert, kliknięć, pokazanych reklam i przyznanych nagród dla obrotu/cofnięcia,
ratunku i Daily, a także widoków ofert/otwarć/checkoutów/potwierdzonych transakcji.
Liczniki boosterów są unikalnymi dostępnymi ofertami dla danego rodzaju i etapu
limitu w próbie, żeby odświeżenie panelu nie udawało kolejnego wyświetlenia.
To **dane tego zapisu**, nie analityka wszystkich graczy. Nie dodano serwera.
Przy problemie na telefonie skopiuj ten raport oraz Status reklam.

Źródła pozostają na tej samej gałęzi **`automatic-2.0.4`**, po commicie
`30c80fa`. Nie wysłano gry na produkcję Play.
