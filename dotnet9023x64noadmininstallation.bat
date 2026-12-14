@echo off
setlocal enabledelayedexpansion

set "TARGET_DIR=%USERPROFILE%\dotnet"
set "DEFAULT_VER=9.0.23"
set "ARCH=win-x64"

echo ========================================================
echo   .NET No-Admin Installer (Benutzerverzeichnis)
echo ========================================================
echo.

set /p "DOTNET_VER=Welche .NET-Version soll eingerichtet werden? [Enter = %DEFAULT_VER%]: "
if "!DOTNET_VER!"=="" set "DOTNET_VER=%DEFAULT_VER%"

echo.
echo Welche Runtime wird benoetigt?
echo   [1] Windows Desktop Runtime (empfohlen fuer Desktop-Apps / Lively)
echo   [2] Nur .NET Runtime (Basis)
echo   [3] Beide Runtimes (Core + WindowsDesktop)
set /p "MODE_CHOICE=Auswahl [1/2/3, Enter = 1]: "
if "!MODE_CHOICE!"=="" set "MODE_CHOICE=1"

set "NEED_CORE=0"
set "NEED_DESK=0"

if "!MODE_CHOICE!"=="1" set "NEED_DESK=1"
if "!MODE_CHOICE!"=="2" set "NEED_CORE=1"
if "!MODE_CHOICE!"=="3" (
    set "NEED_CORE=1"
    set "NEED_DESK=1"
)

if "!NEED_CORE!"=="0" if "!NEED_DESK!"=="0" (
    echo Ungueltige Auswahl. Nutze Standard [1] Windows Desktop Runtime.
    set "NEED_DESK=1"
)

echo.
echo [1/4] Suche passende ZIP-Dateien fuer Version !DOTNET_VER! (!ARCH!)...

set "CORE_ZIP="
set "DESK_ZIP="

set "SEARCH_DIRS=%USERPROFILE%\Downloads;%USERPROFILE%\Desktop;%USERPROFILE%\Documents;%~dp0;%USERPROFILE%\AppData\Local\Temp"

for %%D in ("%SEARCH_DIRS:;=","%") do (
    if exist "%%~D" (
        if "!NEED_CORE!"=="1" if not defined CORE_ZIP (
            for /r "%%~D" %%F in ("dotnet-runtime-!DOTNET_VER!-!ARCH!.zip") do (
                if exist "%%F" if not defined CORE_ZIP set "CORE_ZIP=%%F"
            )
        )
        if "!NEED_DESK!"=="1" if not defined DESK_ZIP (
            for /r "%%~D" %%F in ("windowsdesktop-runtime-!DOTNET_VER!-!ARCH!.zip") do (
                if exist "%%F" if not defined DESK_ZIP set "DESK_ZIP=%%F"
            )
        )
    )
)

rem Fallback: Falls exakte Version nicht gefunden wurde, nach passender Runtime-ZIP im Hauptordner suchen
if "!NEED_CORE!"=="1" if not defined CORE_ZIP (
    for %%D in ("%SEARCH_DIRS:;=","%") do (
        if exist "%%~D" if not defined CORE_ZIP (
            for %%F in ("%%~D\dotnet-runtime-*-!ARCH!.zip") do (
                if exist "%%F" if not defined CORE_ZIP set "CORE_ZIP=%%F"
            )
        )
    )
)

if "!NEED_DESK!"=="1" if not defined DESK_ZIP (
    for %%D in ("%SEARCH_DIRS:;=","%") do (
        if exist "%%~D" if not defined DESK_ZIP (
            for %%F in ("%%~D\windowsdesktop-runtime-*-!ARCH!.zip") do (
                if exist "%%F" if not defined DESK_ZIP set "DESK_ZIP=%%F"
            )
        )
    )
)

if "!NEED_CORE!"=="1" if not defined CORE_ZIP (
    echo FEHLER: Keine passende dotnet-runtime-*-!ARCH!.zip gefunden!
    echo Gepruefte Ordner: %SEARCH_DIRS%
    pause
    exit /b 1
)

if "!NEED_DESK!"=="1" if not defined DESK_ZIP (
    echo FEHLER: Keine passende windowsdesktop-runtime-*-!ARCH!.zip gefunden!
    echo Gepruefte Ordner: %SEARCH_DIRS%
    pause
    exit /b 1
)

echo Gefundene Archive:
if defined CORE_ZIP echo   - Core Runtime   : "!CORE_ZIP!"
if defined DESK_ZIP echo   - Desktop Runtime: "!DESK_ZIP!"

echo.
echo [2/4] Erstelle %TARGET_DIR% und entpacke ausgewaehlte Runtimes...
if not exist "%TARGET_DIR%" mkdir "%TARGET_DIR%"

if defined CORE_ZIP (
    tar -xf "!CORE_ZIP!" -C "%TARGET_DIR%"
    if errorlevel 1 (
        echo FEHLER beim Entpacken von "!CORE_ZIP!"!
        echo Tipp: Falls eine App die Runtime nutzt, vorher beenden.
        pause
        exit /b 1
    )
)

if defined DESK_ZIP (
    tar -xf "!DESK_ZIP!" -C "%TARGET_DIR%"
    if errorlevel 1 (
        echo FEHLER beim Entpacken von "!DESK_ZIP!"!
        echo Tipp: Falls eine App die Runtime nutzt, vorher beenden.
        pause
        exit /b 1
    )
)

echo.
echo [3/4] Setze DOTNET_ROOT und Benutzer-PATH...
setx DOTNET_ROOT "%TARGET_DIR%" >nul

for /f "tokens=2*" %%A in ('reg query "HKCU\Environment" /v Path 2^>nul') do set "USER_PATH=%%B"
if not defined USER_PATH (
    setx PATH "%TARGET_DIR%" >nul
) else (
    echo !USER_PATH! | find /i "%TARGET_DIR%" >nul
    if errorlevel 1 (
        setx PATH "!USER_PATH!;%TARGET_DIR%" >nul
    )
)

set "DOTNET_ROOT=%TARGET_DIR%"
set "PATH=%TARGET_DIR%;%PATH%"

echo.
echo [4/4] Installierte Runtimes in %TARGET_DIR%:
if exist "%TARGET_DIR%\dotnet.exe" (
    "%TARGET_DIR%\dotnet.exe" --list-runtimes
) else (
    echo FEHLER: dotnet.exe nicht in %TARGET_DIR% gefunden.
    pause
    exit /b 1
)

echo.
echo Fertig! (Fuer andere neue Programme nach einmal Ab- und Anmelden voll aktiv.)
pause