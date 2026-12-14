# .NET No-Admin Installer (`dotnet-no-admin-installer`)

An interactive Windows batch script (`dotnet9023x64noadmininstallation.bat`) to set up .NET runtimes (`win-x64`) in user space (`%USERPROFILE%\dotnet`) **without administrator privileges**—ideal for restricted or managed PCs (such as school or locked-down workstations).

## Key Features
- **Interactive Version & Runtime Selection:** Choose your target .NET version at startup (defaults to `9.0.23`) and pick which runtime to configure:
  - `[1]` **Windows Desktop Runtime** (recommended for desktop apps such as Lively Wallpaper)
  - `[2]` **Base .NET Runtime** (`dotnet-runtime`)
  - `[3]` **Both Runtimes** (Core + Windows Desktop)
- **Automatic ZIP File Finder:** Scans common folders (`Downloads`, `Desktop`, `Documents`, the script directory, and `AppData\Local\Temp`) for matching `dotnet-runtime-*-win-x64.zip` and `windowsdesktop-runtime-*-win-x64.zip` archives, with a fallback match if an exact version number isn't found.
- **No-Admin Environment Setup:** Extracts archives via `tar` into `%USERPROFILE%\dotnet`, persists `DOTNET_ROOT` and updates user `PATH` via `setx`, activates them in the current session, and verifies installed runtimes with `dotnet.exe --list-runtimes`.

## Requirements
1. Download the official `.zip` runtime archive(s) for `win-x64` from Microsoft (for example `dotnet-runtime-9.0.23-win-x64.zip` and/or `windowsdesktop-runtime-9.0.23-win-x64.zip`).
2. Place the `.zip` file(s) in `Downloads`, `Desktop`, `Documents`, `AppData\Local\Temp`, or next to `dotnet9023x64noadmininstallation.bat`.
3. Close any running application that might hold `.dll` files open in `%USERPROFILE%\dotnet` before re-running.

## Usage
1. Run `dotnet9023x64noadmininstallation.bat` from Command Prompt or PowerShell (`.\dotnet9023x64noadmininstallation.bat`).
2. Enter the desired .NET version (or press `Enter` for `9.0.23`) and select `[1]`, `[2]`, or `[3]`.
3. Wait for extraction, environment variable configuration, and the `dotnet.exe --list-runtimes` verification output.

> **Note:** `DOTNET_ROOT` and `PATH` are applied immediately inside the script's session; other newly launched apps may pick up the updated user environment variables after signing out and back in.
