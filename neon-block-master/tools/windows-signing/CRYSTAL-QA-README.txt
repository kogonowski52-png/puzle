NEON BLOCK MASTER CRYSTAL EDITION 2.2.0 — WEWNĘTRZNE TESTY PLAY

1. Rozpakuj cały ZIP w systemie Windows. Przygotuj JDK 21 (np. Microsoft OpenJDK).
2. Upewnij się, że posiadasz ten sam klucz upload, którego używała poprzednia
   aktualizacja gry. Domyślna ścieżka to
   %USERPROFILE%\NeonBlockMaster-Signing\neon-upload.p12
   Domyślny alias używany przez tę aplikację to upload.
3. Uruchom podpisz.cmd i podaj hasło w oknie PowerShell. Hasło jest odczytywane
   bez wyświetlania. Możesz wskazać inny katalog klucza, uruchamiając w PowerShell
   .\podpisz.ps1 -KeyDirectory 'C:\katalog-klucza'
4. Skrypt sprawdza pakiet, tryb testowy, jednostki demonstracyjne Google,
   sumę SHA-256 AAB i odcisk dotychczasowego certyfikatu upload.
   Po podpisaniu ponownie sprawdza podpis i certyfikat w wynikowym AAB.
5. Plik wynik\neon-block-master-2.2.0-play-internal-signed.aab jest przeznaczony
   do wewnętrznego toru testów Play. Załączony raport podpisu jest lokalny.
6. W Play Console wybierz Testy wewnętrzne, skonfiguruj testerów licencji
   i produkty jednorazowe. Instaluj z linku testowego Play. Pozwala to sprawdzić
   Billing i konfigurację UMP właściciela z demonstracyjnymi jednostkami reklam.
   Wydanie testowe nie jest przeznaczone do publicznego toru produkcyjnego.

Paczka nie zawiera prywatnego klucza ani haseł. Skrypt nie łączy się z Play.
Jeśli odcisk certyfikatu różni się od certyfikatu upload w Play Console,
sprawdź status ewentualnego resetu klucza przed podpisaniem.
