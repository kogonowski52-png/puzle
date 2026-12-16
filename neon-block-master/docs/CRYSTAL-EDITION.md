# Neon Block Master Crystal Edition 2.2.0

Kod Androida 19. Zmiany są na gałęzi `crystal-edition`, bazującej na pełnym kodzie 2.1.0. Identyfikator aplikacji Play pozostaje `com.neonblockmaster.puzzle`. [Audyt wersji wyjściowej](CRYSTAL-AUDYT.md).

## Uruchomienie i kampania

W chmurze wykonaj `source /workspace/toolchain/activate.sh` i przejdź do `/workspace/puzle/neon-block-master`. Godot 4.6.3 uruchamia grę poleceniem `godot --path .`. Przed pierwszym uruchomieniem wykonaj `godot --headless --path . --editor --import --quit`. `bash tools/test.sh` używa osobnych danych. Test renderowanego przepływu to `godot --path . --script tests/gui_crystal_slice.gd`. Wymaga działającego wyświetlacza. Zmienna `CRYSTAL_CAPTURES` wskazuje opcjonalny katalog na zrzuty PNG.

Kampania zawiera 50 poziomów w pięciu światach. `python3 tools/generate_crystal_campaign.py` odtwarza światy 2–5. Pierwsze 10 poziomów pochodzi z wcześniejszej kampanii. Zestaw testów wykonuje rozwiązanie każdego poziomu w mechanice Godot i sprawdza odtwarzanie zapisu po ruchach. Progresja trudności wymaga oceny graczy przed przygotowaniem poziomów 51–300.

Trzy gwiazdki odpowiadają liczbie ruchów z rozwiązania wzorcowego lub mniejszej. Dwie przyznawane są za maksymalnie dwa dodatkowe ruchy. Jedna oznacza ukończenie w większej liczbie ruchów lub z kontynuacją reklamową. Najlepsza ocena się zachowuje. Starsze ukończenia bez zapisanej liczby ruchów mają znacznik ukończenia. Kolejne podejście może uzupełnić ocenę. Pierwsze ukończenie poziomu daje 20 monet. Zatwierdzenie przed przejściem do sklepu zapisuje nagrodę raz.

Classic, Time Attack i Daily nadal korzystają z wcześniejszych zasad. Misje obejmują tygodniową skrzynię za pięć partii, nagrodę za pierwszy świat, siedmiodniową serię i lokalne miesięczne wydarzenie za pięć różnych wyzwań Daily. Stan zapisuje się lokalnie. Ograniczenia oparte na datach chronią przed prostym cofnięciem zegara. Wiarygodny czas i odzyskanie zużytych zakupów po usunięciu danych wymagają usługi serwerowej.

## Google Play i zakupy

| Identyfikator | Typ | Zawartość |
| --- | --- | --- |
| `neon_plus` | Trwały, istniejący | Bez automatycznych reklam, motyw Galaxy i efekt Nova |
| `rescue_pack_10_20` | Zużywalny, istniejący | 10 młotków, 20 zmian |
| `tactical_pack_5_3` | Zużywalny, istniejący | 5 obrotów, 3 cofnięcia |
| `starter_pack` | Trwały, proponowany | Motyw Szafir |
| `crystals_500` | Zużywalny, proponowany | 500 kryształów |
| `crystals_1200` | Zużywalny, proponowany | 1200 kryształów |
| `crystals_3500` | Zużywalny, proponowany | 3500 kryształów |
| `seasonal_premium_pack` | Trwały, proponowany | Motyw Przesilenie |

W Play Console skonfiguruj pięć proponowanych identyfikatorów jako produkty jednorazowe. Ustaw jedną domyślną ofertę zakupu i ceny w odpowiednich krajach. Użyj konta testera licencji oraz instalacji z wewnętrznej ścieżki Play. Sprawdź wyświetlanie zlokalizowanej ceny, bramkę rodzica, anulowanie i płatność oczekującą. Przy płatności testowej sprawdź potwierdzenie po wznowieniu, brak podwójnej nagrody po restarcie i możliwość ponownego kupienia pakietu po konsumpcji. Na tym samym koncie przeinstaluj aplikację i sprawdź przywrócenie trwałych motywów oraz Neon Plus. Lokalny bilans kryształów w już skonsumowanych pakietach nie jest odtwarzany przez Play po usunięciu danych aplikacji.

Mostek Androida weryfikuje podpis i identyfikator pakietu. Zapisuje uprawnienie i skrót potwierdzenia przed konsumpcją lub potwierdzeniem przez Google. Zakupy ze scenariuszy z kontrolowanymi zdarzeniami są testami kodu. Osobny APK `com.neonblockmaster.puzzle.preview` korzysta z demonstracyjnych reklam Google i ma wyłączony checkout. Paczka AAB ma konfigurację Play oraz istniejący publiczny klucz licencyjny. Podpisz ją dotychczasowym kluczem upload przed użyciem na ścieżce wewnętrznej. Przykład lokalny, z hasłem podanym w interaktywnym terminalu:

```sh
jarsigner -keystore /sciezka/do/dotychczasowego-klucza.p12 \
  -signedjar crystal-play-signed.aab neon-block-master-crystal-2.2.0-unsigned.aab ALIAS
jarsigner -verify crystal-play-signed.aab
```

## Reklamy i diagnostyka

Początkowa częstotliwość automatyczna to co najmniej trzy zakończone partie i 90 sekund aktywnej gry. Limit to dwie reklamy w sesji i cztery w dniu. Reklama może pojawić się tylko na granicy zakończonej partii. Samouczek jest chroniony, a przy braku gotowej reklamy gra przechodzi dalej od razu. Neon Plus blokuje automatyczne emisje. Dobrowolne reklamy nagradzane mają osobny próg 60 sekund i zapisują nagrodę po zdarzeniu earned SDK. Skrzynia reklamowa zawiera 25 monet, raz na dzień. Stan ładowania, wyświetlenie, zamknięcie, nagroda, błąd oraz limity są dostępne w diagnostyce reklam.

`assets/crystal_features.json` zawiera progi i przełączniki automatycznych reklam, dobrowolnych reklam, ofert Play i lokalnych zdarzeń analitycznych. Adapter zapisuje ograniczony plik JSONL na urządzeniu, bez tokenów i wysyłania danych. Zdarzenie wyświetlenia automatycznej reklamy w analityce wynika z callbacku impression. Przed publiczną dystrybucją właściciel musi potwierdzić Families dla obecnego SDK, UMP, publiczną politykę i app-ads.txt oraz wykonać próbę na Androidzie. Snapshot chmury, testy lokalne i podpis techniczny nie ustanawiają gotowości konta Play.
