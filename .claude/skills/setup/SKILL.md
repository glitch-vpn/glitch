---
name: setup
description: Find out what this machine and its contributor have, and keep it in AGENTS.local.md — the OS and the shell, the Flutter and Android SDKs, administrator or not, an installed Glitch and its service, a phone, a TV or an emulator, and the agent tools, models and limits the contributor has and how they want them used — and which skill to load for each. Load it before running anything in a session, on a checkout with no AGENTS.local.md, when the contributor's tools or devices change, and whenever a command behaves as if the machine were another.
---

# What this machine and its contributor have

`AGENTS.local.md` at the checkout's root holds the facts of one machine and the person working on it. It is never
committed: what is in it is true of one machine and one set of subscriptions, and a rule that holds for everyone
goes into AGENTS.md or a skill instead. Every agent reads it first where it exists (AGENTS.md, *Where the rules
live*); Claude Code loads it through `CLAUDE.md`.

Check, do not assume: a fact remembered from another session may belong to another machine, and what the commands
below answer is the later word.

## A checkout with no AGENTS.local.md

1. Find what the commands below can find, and write it down.
2. Ask the contributor, in one message, what no command can answer (*What to ask*), offering what you found as the
   default for each.
3. Write `AGENTS.local.md` in the shape below, show it, and correct it from the answer.

Afterwards, change the file when a fact changes, in the session that finds it, with the date.

## What to ask

- Which agent tools they work with — Claude Code, Codex, Antigravity, Cursor, any other — and on which
  subscriptions; which models each offers them (`cursor-agent models`, `agy models` list them) and the limits they
  know of.
- How they want them used: which tool builds by default, whether reviews run on another model, whether remote or
  cloud agents are allowed for this checkout.
- For every role, record both Claude Code and Codex alternatives with explicit model and effort.
  Read Claude frontmatter and the Codex comment in `.claude/agents/<role>.md`. Keep the defaults
  where supported, list exceptions, and mark unavailable combinations. Include ordinary and complex
  coordination plus high-risk review. Check CLI versions, supported effort levels, local overrides
  and rules for included usage. Keep the person's active coordinator choice. Follow the effort ceiling
  in AGENTS.md. Validate the wrappers with `agent-clis` and choose a private journal path for `usage`.
- Which attached phones and TVs are test devices, whether anything personal is on them, and what may be installed,
  removed or reset on them.
- Anything on the machine that agents must leave alone (an installed Glitch and its service, another app's
  data).

## The OS and the shell

- In a POSIX shell, `uname -s`: `MINGW64_NT-*` or `MSYS_NT-*` is Git Bash on Windows, `Linux` is Linux, `Darwin` is
  macOS.
- In PowerShell, `$PSVersionTable.PSEdition` says `Desktop` for Windows PowerShell 5.1 and `Core` for PowerShell 7.
- On Windows load `windows-host` before running anything.
- Windows in another language names its built-in accounts in that language, and the display language can differ
  from the system locale: `(Get-UICulture).Name` and `(Get-WinSystemLocale).Name` (`windows-host`, *Built-in
  accounts by SID*).

## The SDKs

- `command -v flutter dart` (in PowerShell, `(Get-Command flutter).Source`), `flutter --version`, and `PUB_CACHE`.
  A machine that reaches one folder by two paths (a junction, a symlink) builds from one of them only
  (`windows-host`, *One path to the checkout*).
- The pinned plugin's source (what it is the authority on: `docs/map/vpn.md`, *The plugin is the only way in*):
  `$PUB_CACHE/git/` holds one `glitch_vpn_core_plugin-<ref>` folder per ref; the ref in use is in `pubspec.lock`.
- The Android SDK: `flutter doctor -v` names it, as do `ANDROID_HOME` and `ANDROID_SDK_ROOT`.
- The Windows toolchain: `flutter doctor -v` reports Visual Studio; with it, `flutter run -d windows` builds and
  runs the app.

## Administrator or not

- Windows: `net session` succeeds only in an elevated shell; or, in PowerShell,
  `([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)`.
- What needs an administrator the session lacks — installing the app for everyone, a UAC prompt — goes to the
  person (`docs/qa/user-checklists.md`).

## An installed Glitch

- `Get-Service GlitchVpnCore -ErrorAction SilentlyContinue` says whether the installer's service is here and
  running; `(Get-CimInstance Win32_Service -Filter "Name='GlitchVpnCore'").PathName` names its binary. A live run
  shares the machine with it: note it, and leave it alone.

## A phone, a TV or an emulator

- `adb devices -l` lists each device with its serial and model; with more than one, every command names its
  `-s <serial>`.
- `adb -s <serial> shell getprop ro.product.manufacturer` names the maker, and `getprop ro.miui.ui.version.name`
  answers non-empty on MIUI. A vendor ROM refuses parts of the ordinary flow: load `android-device`.
- Emulators: `<Android SDK>/emulator/emulator -list-avds`.

## The agent tools

- `command -v claude codex agy cursor-agent` (on Windows also `%LOCALAPPDATA%\Programs\OpenAI\Codex\bin`,
  `%LOCALAPPDATA%\agy\bin` and `%LOCALAPPDATA%\cursor-agent`), and each one's `--version`.
- Where each keeps its permissions (Codex: `~/.codex/config.toml`; Antigravity:
  `~/.gemini/antigravity-cli/settings.json`; Cursor: `~/.cursor/cli-config.json`): what they allow decides what a
  brief may ask (`agent-clis`).

## The shape of AGENTS.local.md

```
# This machine

## The contributor
<who works here, how they want to be answered, decisions of theirs that hold for this checkout only>

## Agent tools
<each tool: where it is, its version, the subscription, its models, the limits known, its permissions>
<how they are used: the default builder, the reviewers, remote agents allowed or not>
| Role | Claude Code | Codex | Antigravity | Cursor |
<one row per role and coordination tier with model and effort, availability and any exceptions>

## The machine
<the OS, display language and system locale, administrator or not; the one path to build from; where the
Flutter SDK, the Android SDK, Gradle and the pub cache are, and the Flutter version; tools off PATH (such as Inno
Setup's ISCC.exe) and which shells and helpers exist (jq, Python, pwsh)>

## Glitch installed here
<installed or not, where, whether its service runs>

## Devices
<each phone, TV and emulator: serial, maker, model, ROM, the packages of this app on it, what may be done on it,
and on a ROM that asks before an install, where its install button is, read off a screenshot (android-device)>
```

## Which skill for which

| Found | Load |
|---|---|
| Windows, any shell | `windows-host` |
| A walk that reboots, installs filters or a service, or needs a machine without one | `windows-vm` |
| A phone or an emulator on adb | `android-device` |
| A golden to compare or redraw | `goldens` |
| A role to run in Claude Code, Codex, Antigravity or Cursor | `agent-clis` |
