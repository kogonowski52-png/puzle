# Audyt wyjściowy Crystal Edition

## Baza projektu

Na GitHubie HEAD wskazywał `apk-download` (`a40f07a`). Zawiera APK, paczkę z AAB i zweryfikowane sumą SHA-256 źródła ZIP wersji 2.1.0 (versionCode 18). Kompletne źródła do edycji są w katalogu `neon-block-master` na `automatic-2.0.4` (`4ed50fc`). Porównanie ZIP z drzewem Git wykazało zmianę jedynie w pliku uruchamiającym podpisywanie na Windows. Punktem startowym lokalnej gałęzi `crystal-edition` jest `4ed50fc`.

## Rozgrywka, dane i wygląd

- Kampania ma 10 poziomów z zapisanymi rozwiązaniami, celami i osobnym zapisem próby. Pozostałe tryby to Classic, Time Attack (180 s z bonusami) oraz deterministyczne Daily Challenge.
- Waluta Neon Coins. Pierwsze ukończenie poziomu daje 20 monet, pierwsze uruchomienie danego dnia 15, Daily 80, nowy rekord 10. Część motywów i efektów jest dostępna za monety. ION i TIDAL to nagrody za kampanię i pięć różnych Daily.
- Zasoby obejmują tło, ikony boosterów, motywy planszy i syntetyzowane audio. Większość interfejsu buduje bezpośrednio `scripts/main.gd` we współrzędnych 720 × 1280. Wydłużony ekran ma wolną przestrzeń wokół centralnego obszaru. Proste karty i panel wyników słabo rozróżniają funkcje. Rozgrywka jest oddzielona od rysowania w `board.gd` i `board_view.gd`.
- `Store` zapisuje lokalny JSON w wersji schematu 1 i odzyskuje poprzedni poprawny plik z kopii. Domyślne wartości i walidacja pozwalają odczytywać starsze zapisy. W zapisie znajdują się m.in. stany rozgrywek, ukończone poziomy, przedmioty, ustawienia, nagrody i rozliczone podpisane zakupy. Ekonomia ma jeden bilans. Zegar i pliki lokalne pozostają pod kontrolą urządzenia.
- Boostery obejmują młotek, zmianę zestawu, obrót i cofnięcie. Rotacja i cofnięcie zachowują rozliczone nagrody i rozdzielają zakup lub doładowanie od użycia.

## Android i monetyzacja

- Godot 4.6.3, min API 24, target API 36, ARM64. Preset Play używa `com.neonblockmaster.puzzle`; izolowany APK testowy używa `com.neonblockmaster.puzzle.preview`. Manifest jest wynikiem scalenia przez Gradle. Eksporter reklam usuwa deklaracje AD_ID, wybrane uprawnienia Privacy Sandbox i telefonii. Mostek Billing dodaje uprawnienie `com.android.vending.BILLING`.
- Poing AdMob 4.3.1, Google Mobile Ads 24.9.0, UMP 4.0.0. Profil rodzinny child-directed/under-age/G/npa=1. Desktop nie inicjuje natywnego SDK. Wersja testowa używa demonstracyjnych identyfikatorów Google. Wariant produkcyjny wymaga konfiguracji wydawcy i potwierdzenia aktualnego statusu Families dla zastosowanej wersji SDK.
- Rewarded wymaga zdarzenia SDK i ma próg 60 s. Istnieją m.in. ratunek, restart z młotkiem, doładowanie, bonus za Daily i alternatywne ścieżki nagród. Automatyczna reklama jest ograniczona do przejścia po zakończonej grze, co dwie partie, z limitem 4 na sesję i 8 dziennie oraz ochroną samouczka. Próg aktywnego czasu wynosi 0 s. Brak gotowej reklamy przepuszcza gracza dalej. Neon Plus chroni przed automatycznymi reklamami.
- Google Play Billing 8.0.0. `neon_plus` to trwałe uprawnienie (Galaxy + Nova i usunięcie reklam automatycznych). `rescue_pack_10_20` daje 10 młotków i 20 zmian, `tactical_pack_5_3` 5 obrotów i 3 cofnięcia. Oba pakiety są zużywalne. Cena pochodzi z katalogu Play. Mostek weryfikuje podpis, zapisuje nagrodę z potwierdzeniem przed konsumpcją/ack, a zakup trwały można przywrócić. Zużyte zakupy i lokalne przedmioty nie mają odzyskiwania po skasowaniu danych. Brak zdalnego zapisu rozliczeń, synchronizacji i analityki produktowej.
- Materiały z wcześniejszych wydań dokumentują testy kontrolowanych zdarzeń oraz podglądy katalogu. Faktyczna emisja i zakup wymagają instalacji z odpowiedniej ścieżki Play i konta testowego.

## Weryfikacja bazy

W Godot 4.6.3 suite `tools/test.sh` zakończyła 10 grup GDScript (w tym 60 symulowanych gier, rozwiązanie wszystkich 10 poziomów, testy interakcji, Billing i reklam) oraz 22 testy Python. Na rendererze OpenGL pod Xvfb zaliczono 14 sprawdzeń scenariusza rzeczywistego interfejsu, z dotykowym zwycięstwem, porażką i darmowym restartem. Testy reklam i Billing używają kontrolowanych zdarzeń. Android fizyczny pozostaje poza zasięgiem tych prób.
