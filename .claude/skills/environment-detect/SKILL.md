---
name: environment-detect
description: Tell what this machine is and what is attached to it — the OS and the shell, the Flutter and Android SDKs and the pub cache, administrator or not, an installed Glitch VPN and its service, a phone or an emulator — and which skill to load for each. Load it before running anything in a session — a build, a test, a live run — and whenever a command behaves as if the machine were another.
---

# What this machine is

Check, do not assume: a fact remembered from another session may belong to another machine.
`CLAUDE.local.md`, where there is one, records this machine's facts; what the commands below answer is
the later word.

## The OS and the shell

- In a POSIX shell, `uname -s`: `MINGW64_NT-*` or `MSYS_NT-*` is Git Bash on Windows, `Linux` is
  Linux, `Darwin` is macOS.
- In PowerShell, `$PSVersionTable.PSEdition` says `Desktop` for Windows PowerShell 5.1 and `Core` for
  PowerShell 7.
- On Windows load `windows-host` before running anything.
- Windows in another language names its built-in accounts in that language, and the display language
  can differ from the system locale: `(Get-UICulture).Name` and `(Get-WinSystemLocale).Name`
  (`windows-host`, *Built-in accounts by SID*).

## The SDKs

- `command -v flutter dart` (in PowerShell, `(Get-Command flutter).Source`), `flutter --version`, and
  `PUB_CACHE`. A machine that reaches one folder by two paths (a junction, a symlink) builds from one
  of them only (`windows-host`, *One path to the checkout*).
- The pinned plugin's source (what it is the authority on: `docs/map/vpn.md`, *The plugin is the
  only way in*): `$PUB_CACHE/git/` holds one `glitch_vpn_core_plugin-<ref>` folder per ref; the ref
  in use is in `pubspec.lock`.
- The Android SDK: `flutter doctor -v` names it, as do `ANDROID_HOME` and `ANDROID_SDK_ROOT`.
- The Windows toolchain: `flutter doctor -v` reports Visual Studio; with it, `flutter run -d windows`
  builds and runs the app.

## Administrator or not

- Windows: `net session` succeeds only in an elevated shell; or, in PowerShell,
  `([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)`.
- What needs an administrator the session lacks — installing the app for everyone, a UAC prompt —
  goes to the person (`docs/qa/user-checklists.md`).

## An installed Glitch VPN

- `Get-Service GlitchVpnCore -ErrorAction SilentlyContinue` says whether the installer's service is
  here and running; `(Get-CimInstance Win32_Service -Filter "Name='GlitchVpnCore'").PathName` names
  its binary. A live run shares the machine with it: note it, and leave it alone.

## A phone or an emulator

- `adb devices -l` lists each device with its serial and model; with more than one, every command
  names its `-s <serial>`.
- `adb -s <serial> shell getprop ro.product.manufacturer` names the maker, and
  `getprop ro.miui.ui.version.name` answers non-empty on MIUI. A vendor ROM refuses parts of the
  ordinary flow: load `android-device`.
- Emulators: `<Android SDK>/emulator/emulator -list-avds`.

## What `CLAUDE.local.md` records

Each machine keeps its own `CLAUDE.local.md` at the checkout's root, never committed. Record each fact
the machine has, found as the line says:

- The OS, its display language and system locale, and whether a session runs as administrator (above).
- The one path to build from, where a junction or a symlink reaches the checkout by two:
  `(Get-Item <folder>).LinkType` and `.Target` in PowerShell, `readlink -f` elsewhere.
- Where the Flutter SDK, the Android SDK, Gradle and the pub cache are, and the Flutter version.
- Where a tool off PATH lives, such as Inno Setup's `ISCC.exe` (under `%LOCALAPPDATA%\Programs` or
  `Program Files (x86)`), and which shells and helpers exist (`jq`, Python, `pwsh`).
- Whether a Glitch VPN is installed, where, and whether its service runs (above).
- The phone: its serial, maker, model and ROM, the packages of this app on it, and on a ROM that asks
  before an install, where its install button is, read off a screenshot (`android-device`).
- The emulators the SDK lists.

## Which skill for which

| Found | Load |
|---|---|
| Windows, any shell | `windows-host` |
| A phone or an emulator on adb | `android-device` |
| A golden to compare or redraw | `goldens` |
