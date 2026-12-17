# Crystal Edition 2.2.0, kod 20 — wyniki QA

- Regresja Godot 4.6.3 i 22 testy Python zakończyły się powodzeniem przy zablokowanych gniazdach IPv4/IPv6 w procesie testowym. W kampanii zaliczono 742 sprawdzenia. Rozwiązano wszystkie 50 poziomów w źródłach i na skompilowanych zasobach AAB.
- Test renderowany zaliczył 91 sprawdzeń i zapisał 35 rzeczywistych zrzutów. Kontrolowane odpowiedzi Billing/AdMob są oznaczone na klatkach. Włączono trzy proporcje ekranu. Film pokazuje faktyczne działanie wersji desktopowej.
- Podpis APK v2/v3 oraz wyrównanie ZIP 16 KiB sprawdzono przy użyciu Android SDK Build Tools 36.1.0. Wersja APK ma odrębny pakiet `com.neonblockmaster.puzzle.preview`.
- Bundletool zweryfikował wewnętrzny AAB `com.neonblockmaster.puzzle`. Manifest ma kod 20, target API 36, ARM64 oraz wpisy natywnych modułów. W paczce jest 50 poziomów, Billing 8 i demonstracyjne jednostki reklam. AAB nie zawiera podpisu.
- PowerShell 7.4 i JDK 21 na Linuksie odrzuciły brak klucza oraz niezgodny odcisk. Testowy kandydat z lokalnym certyfikatem kontrolnym przeszedł podpisanie, `jarsigner -verify` i walidację bundletool. Paczka do dystrybucji zawiera odcisk dotychczasowego certyfikatu upload właściciela. Klucz właściciela i uruchomienie na Windows nie były dostępne do testu.
- Fizyczny telefon i aktywny katalog właściciela w Play Console nie były dostępne. Zakupy i reklamy zweryfikowano na poziomie kodu, artefaktów i kontrolowanych zdarzeń SDK. Do próby na telefonie służy test wewnętrzny opisany w audycie.
