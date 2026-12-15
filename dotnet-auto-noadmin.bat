@echo off
setlocal enabledelayedexpansion

set "TARGET=%USERPROFILE%\dotnet"
set "FOUND=0"
set "SUCCEEDED=0"
set "FAILED=0"
set "DOWNLOADS_DIR=%USERPROFILE%\Downloads"
set "DESKTOP_DIR=%USERPROFILE%\Desktop"
set "SCRIPT_DIR=%~dp0"
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"

echo ==========================================
echo   .NET Auto-Installer (Ohne Admin)
echo ==========================================
echo Suche automatisch nach .NET ZIP-Dateien...
echo.

where tar >nul 2>&1
if errorlevel 1 (
    echo FEHLER: Das Windows-Tool tar wurde nicht gefunden.
    echo Verwende eine aktuelle Windows-Version mit tar-Unterstuetzung.
    pause
    exit /b 1
)

if not exist "%TARGET%" (
    mkdir "%TARGET%" 2>nul
    if errorlevel 1 (
        echo FEHLER: Konnte Zielordner %TARGET% nicht erstellen!
        pause
        exit /b 1
    )
)

call :scan_dir "%DOWNLOADS_DIR%"
call :scan_dir "%DESKTOP_DIR%"
if /i not "%SCRIPT_DIR%"=="%DOWNLOADS_DIR%" if /i not "%SCRIPT_DIR%"=="%DESKTOP_DIR%" call :scan_dir "%SCRIPT_DIR%"

if "%FOUND%"=="0" (
    echo.
    echo FEHLER: Keine .NET ZIP-Dateien gefunden!
    echo Gepruefte Ordner:
    echo   - %DOWNLOADS_DIR%
    echo   - %DESKTOP_DIR%
    echo   - %SCRIPT_DIR%
    echo Lege die offiziellen .NET ZIPs dort ab und starte neu.
    pause
    exit /b 1
)

if "%SUCCEEDED%"=="0" (
    echo.
    echo FEHLER: Keine der %FOUND% gefundenen ZIP-Datei(en) konnte entpackt werden.
    pause
    exit /b 1
)

if not exist "%TARGET%\dotnet.exe" (
    echo.
    echo FEHLER: Nach dem Entpacken wurde %TARGET%\dotnet.exe nicht gefunden.
    echo Pruefe, ob die ZIP-Dateien gueltige .NET-Archive fuer Windows sind.
    pause
    exit /b 1
)

echo.
echo Setze DOTNET_ROOT und PATH fuer den Benutzer...
powershell.exe -NoProfile -NonInteractive -Command "$ErrorActionPreference = 'Stop'; try { $target = $env:TARGET; $userPath = [Environment]::GetEnvironmentVariable('Path', 'User'); $normalizedTarget = $target.TrimEnd([char]92); $entries = @($userPath -split ';' | Where-Object { $_ -and $_.Trim().TrimEnd([char]92) -ine $normalizedTarget }); [Environment]::SetEnvironmentVariable('DOTNET_ROOT', $target, 'User'); [Environment]::SetEnvironmentVariable('Path', (@($target) + $entries) -join ';', 'User') } catch { Write-Error $_; exit 1 }"
if errorlevel 1 (
    echo FEHLER: DOTNET_ROOT oder der benutzerspezifische PATH konnte nicht gespeichert werden.
    pause
    exit /b 1
)

set "DOTNET_ROOT=%TARGET%"
set "PATH=%TARGET%;%PATH%"

echo.
echo Installierte Runtimes:
"%TARGET%\dotnet.exe" --list-runtimes
echo.
echo Installierte SDKs:
"%TARGET%\dotnet.exe" --list-sdks

echo.
if not "%FAILED%"=="0" (
    echo WARNUNG: %SUCCEEDED% ZIP-Datei(en) entpackt, %FAILED% fehlgeschlagen.
    pause
    exit /b 1
)

echo Fertig! (%SUCCEEDED% ZIP-Datei(en) erfolgreich entpackt.)
pause
exit /b 0

:scan_dir
set "DIR=%~1"
if "%DIR:~-1%"=="\" if not "%DIR:~1,2%"==":\" set "DIR=%DIR:~0,-1%"
if not exist "%DIR%" exit /b 0

for %%F in ("%DIR%\dotnet-runtime-*.zip" "%DIR%\windowsdesktop-runtime-*.zip" "%DIR%\aspnetcore-runtime-*.zip" "%DIR%\dotnet-sdk-*.zip") do (
    if exist "%%~fF" (
        set /a FOUND+=1
        echo [!FOUND!] Gefunden: %%~nxF
        echo     Pfad    : %%~fF
        echo     Entpacke nach %TARGET%...
        tar -xf "%%~fF" -C "%TARGET%"
        if errorlevel 1 (
            set /a FAILED+=1
            echo     WARNUNG: Fehler beim Entpacken ^(ggf. laufende App vorher schliessen^).
        ) else (
            set /a SUCCEEDED+=1
        )
    )
)
exit /b 0