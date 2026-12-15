@echo off
setlocal enabledelayedexpansion

set "TARGET=%USERPROFILE%\dotnet"
set "FOUND=0"

echo ==========================================
echo   .NET Auto-Installer (Ohne Admin)
echo ==========================================
echo Suche automatisch nach .NET ZIP-Dateien...
echo.

if not exist "%TARGET%" (
    mkdir "%TARGET%" 2>nul
    if errorlevel 1 (
        echo FEHLER: Konnte Zielordner %TARGET% nicht erstellen!
        pause
        exit /b 1
    )
)

call :scan_dir "%USERPROFILE%\Downloads"
call :scan_dir "%USERPROFILE%\Desktop"
call :scan_dir "%~dp0"

if "%FOUND%"=="0" (
    echo.
    echo FEHLER: Keine .NET ZIP-Dateien gefunden!
    echo Gepruefte Ordner:
    echo   - %USERPROFILE%\Downloads
    echo   - %USERPROFILE%\Desktop
    echo   - %~dp0
    echo Lege die offiziellen .NET ZIPs dort ab und starte neu.
    pause
    exit /b 1
)

echo.
echo Setze DOTNET_ROOT und PATH fuer den Benutzer...
setx DOTNET_ROOT "%TARGET%" >nul

for /f "tokens=2*" %%A in ('reg query "HKCU\Environment" /v Path 2^>nul') do set "USER_PATH=%%B"
if not defined USER_PATH (
    setx PATH "%TARGET%" >nul
) else (
    echo !USER_PATH! | find /i "%TARGET%" >nul
    if errorlevel 1 (
        setx PATH "!USER_PATH!;%TARGET%" >nul
    )
)

set "DOTNET_ROOT=%TARGET%"
set "PATH=%TARGET%;%PATH%"

echo.
echo Installierte Runtimes:
if exist "%TARGET%\dotnet.exe" (
    "%TARGET%\dotnet.exe" --list-runtimes
) else (
    echo Hinweis: dotnet.exe nicht gefunden.
)

echo.
echo Fertig! (%FOUND% ZIP-Datei(en) verarbeitet.)
pause
exit /b 0

:scan_dir
set "DIR=%~1"
if "%DIR:~-1%"=="\" set "DIR=%DIR:~0,-1%"
if not exist "%DIR%" exit /b 0

for %%F in ("%DIR%\dotnet-runtime-*.zip" "%DIR%\windowsdesktop-runtime-*.zip" "%DIR%\aspnetcore-runtime-*.zip" "%DIR%\dotnet-sdk-*.zip") do (
    if exist "%%~fF" (
        set /a FOUND+=1
        echo [!FOUND!] Gefunden: %%~nxF
        echo     Pfad    : %%~fF
        echo     Entpacke nach %TARGET%...
        tar -xf "%%~fF" -C "%TARGET%"
        if errorlevel 1 (
            echo     WARNUNG: Fehler beim Entpacken ^(ggf. laufende App vorher schliessen^).
        )
    )
)
exit /b 0