# .NET Auto-Installer (ohne Administratorrechte)

`dotnet-auto-noadmin.bat` ist ein Windows-Batchskript, das bereits heruntergeladene .NET-ZIP-Archive automatisch im Benutzerverzeichnis `%USERPROFILE%\dotnet` entpackt. Es benötigt keine Administratorrechte und lädt selbst keine Dateien aus dem Internet herunter.

## Unterstützte Archive

Das Skript sucht nach folgenden ZIP-Dateien:

- `dotnet-runtime-*.zip` — .NET Runtime
- `windowsdesktop-runtime-*.zip` — Windows Desktop Runtime
- `aspnetcore-runtime-*.zip` — ASP.NET Core Runtime
- `dotnet-sdk-*.zip` — .NET SDK

Es prüft jeweils die oberste Ordnerebene von `Downloads`, `Desktop` und dem Ordner, in dem das Skript liegt. Lege offizielle .NET-ZIP-Archive für Windows in einen dieser Ordner, bevor du das Skript startest. Zum Entpacken muss `tar` und zum Speichern der Benutzervariablen PowerShell verfügbar sein; beides ist auf aktuellen Windows-Versionen normalerweise vorhanden.

## Verwendung

1. Lade das passende offizielle .NET-ZIP-Archiv herunter und lege es in einen der oben genannten Ordner.
2. Starte `dotnet-auto-noadmin.bat` per Doppelklick oder über die Eingabeaufforderung.
3. Das Skript entpackt alle gefundenen unterstützten Archive nach `%USERPROFILE%\dotnet`.
4. Es setzt `DOTNET_ROOT` und ergänzt den benutzerspezifischen `PATH`, ohne den bestehenden PATH mit `setx` neu zu schreiben. Für die aktuelle Skriptsitzung werden die Umgebungsvariablen ebenfalls angepasst.
5. Falls `%USERPROFILE%\dotnet\dotnet.exe` vorhanden ist, zeigt das Skript die installierten Runtimes (`--list-runtimes`) und SDKs (`--list-sdks`) an.

Das Skript meldet Entpackfehler und gibt bei fehlgeschlagenen Archiven einen Fehlercode zurück. Es prüft außerdem, ob nach dem Entpacken `dotnet.exe` vorhanden ist. Schließe gegebenenfalls laufende Anwendungen, die Dateien im Zielordner verwenden, und starte das Skript erneut. Neue Programme übernehmen die dauerhaft gesetzten Umgebungsvariablen möglicherweise erst nach erneutem Anmelden.
