---
name: windows-host
description: Working on Glitch VPN from a shell on Windows — Git Bash rewriting arguments, cmd eating characters on the way to dart and flutter, backslashes through quoting layers, CRLF, text outside the console's code page, accounts named by SID, building from one path only, the native-library lock between test runs, window sizes under DPI scaling, and the installed service. Load it before running anything on a Windows machine, and when a command there fails or does something other than it says.
---

# Working from a shell on Windows

## Git Bash rewrites a leading slash

Git Bash rewrites a leading-slash argument: `adb push x /sdcard/y` lands at
`C:/Program Files/Git/sdcard/y` and still prints success. Prefix adb commands with
`MSYS_NO_PATHCONV=1`, or `MSYS2_ARG_CONV_EXCL='*'` for `adb shell`. Inno Setup's `ISCC.exe` takes its
options with a leading slash (`/DSourceDir=<folder>`, `/O<folder>`, `/Q`), and Git Bash rewrites
those too: run it with `MSYS2_ARG_CONV_EXCL='*'`, or from PowerShell.

## dart and flutter go through cmd

`dart` and `flutter` are `.bat` files, so every argument passes through cmd.exe, which eats a `^`:
`git diff HEAD^..HEAD` written into a `dart run` argument reaches the script as `HEAD..HEAD`, an empty
range. Name commits by hash or as `HEAD~1`. A `|` in an argument with no space in it reaches cmd
unquoted and cmd runs it as a pipe: `flutter test --name "connect|disconnect"` fails at once. Give such
a pattern a space, or two `--name` options.

## Backslashes do not survive a one-line command

A command handed to `bash -c` from another program — a hook in `.claude/settings.json`, a script
started by Node or Python — goes through the Windows command line's quoting on the way, and runs of
backslashes and quotes come out changed: a `sed 's/\\\\/\\/g'` arrives unterminated. Keep such a
command free of backslashes and put the logic in a script it runs, as `.claude/hooks/` does. The same
holds for the Bash tool's own input: a doubled backslash typed into a heredoc can arrive single, so a
file whose text matters to the backslash is written with the Write tool.

## Line endings

`core.autocrlf` is on here, so a text file checks out with CRLF unless an attribute says otherwise; a
shell script then fails on Linux and macOS. `.claude/hooks/.gitattributes` holds the hooks to LF; a new
script elsewhere needs the same. Python's `write_text` writes CRLF on Windows: pass `newline='\n'`. A
rebase or checkout writes files back with CRLF, so a script that matches text across lines normalises
the line endings before it compares.

## Text outside the console's code page

Cyrillic passed through a bash heredoc is mangled by the console's code page, and so is any other
character outside it — an em dash, an arrow, «quotes». A script carrying any of these is written to a
file first and run from there. Python prints in the console's code page too, and a character outside
it ends the script with a `UnicodeEncodeError`: run it with `PYTHONIOENCODING=utf-8`.

## Built-in accounts by SID

Windows in another locale names its built-in accounts in that language: on a Russian one
`BUILTIN\Administrators` is `BUILTIN\Администраторы` and `NT AUTHORITY\SYSTEM` is localised too, even
where the display language is English. A command that names a built-in account names it by SID
(`icacls … /grant *S-1-5-32-544:F`). `CLAUDE.local.md` says what this machine's are.

## One path to the checkout

Where a junction or a symlink reaches the checkout by a second path, build from one path only
(`CLAUDE.local.md` names it). Flutter records each build's outputs as path strings and deletes the last
build's that the new one did not write, so a build from one path deletes the files another path just
wrote: the app builds without `kernel_blob.bin` and the window fails to start, or without
`AssetManifest.bin` and the fonts, and every icon is a blank box. An editor or another session opened
at the other path does this as surely as a command run there. `flutter clean` clears the record.

Kotlin's incremental compiler stores plugin sources relative to the project, and with a plugin on one
drive and the project on another the Android build fails with `this and base files have different
roots`. Keep the pub cache on the project's drive, and `PUB_CACHE` naming it directly rather than
through a junction from another drive.

## Two test runs share one native library

Concurrent `flutter test` runs in one checkout fight over
`build/native_assets/windows/sqlite3mc.dll` and fail with a file lock. That is contention, not a
failure: run them one after another, or in separate worktrees. A `flutter run` or `flutter build
windows` in that checkout fails the same way while a test run holds the library, at
`flutter_assemble` with MSB8066, so the whole suite runs in its own worktree whenever the person may
build in the checkout. Stopping a background `flutter test` leaves its `flutter_tester.exe`
processes holding the library until they are stopped too. How many files one Windows run starts
at once is capped in `dart_test.yaml` (`docs/map/app-ui.md`, *Tests*).

## Running the app

- The app's own window is driven through Marionette (`marionette`), not by clicks and screenshots; the
  window tools below are for its frame, the tray, UAC and the installer.
- `flutter run -d windows` builds and runs the app here; so does `flutter build windows --debug`, whose
  binary is `build\windows\x64\runner\Debug\glitch.exe` (that running it is part of the work:
  CLAUDE.md, *Environment*).
- An installed Glitch VPN runs the `GlitchVpnCore` service from startup (`CLAUDE.local.md` says
  whether this machine has one). Look before starting anything —
  `Get-Process glitch -ErrorAction SilentlyContinue`, `Get-Service GlitchVpnCore` — and never stop,
  restart or reconfigure a service you did not start.
- A debug build and an installed release share one database (`%APPDATA%\app.glitch.vpn\Glitch\glitch.db`):
  what a walk changes in the debug app — the mode, the engine, a rule — the person's installed app opens
  with. Change only what the walk must, and put each back through the app's own screens before leaving; a
  change that cannot be put back is not made.
- The person may be using the machine during a walk, so nothing a walk sends may reach another window:
  `SendKeys` and a real pointer go to whatever holds the foreground, and once typed a test value and Enter
  into the person's own window (2026-11-14). Post `WM_KEYDOWN`/`WM_KEYUP` (Enter, Tab) and `WM_CHAR` (text)
  to the app's `FLUTTERVIEW` child, hover through Marionette or the VM service, and capture the app's own
  content with Marionette's `take-screenshots` (`PrintWindow(hwnd, PW_RENDERFULLCONTENT)` serves the frame,
  but returns a black image now and then while a drawer is open); `GetCursorInfo` reads the cursor of the window under the real
  pointer, not the app's.
- `GetWindowRect`, `GetClientRect` and `MoveWindow` are virtualised for a thread that has not opted in
  to per-monitor DPI, and a PowerShell thread has not: on a scaled display every number they return is
  divided by the scale, which reads as a bug in the app. Call `SetThreadDpiAwarenessContext(-4)` before
  any other user32 call, or use `GetDpiForWindow`.
- `dart run` starts the program in a `dartvm.exe` child, which outlives a stop of the shell that
  started it: stop the child by its id.
- Windows caches an executable's icon by its path. After `app_icon.ico` changes, the rebuilt
  `glitch.exe` carries the new one while the taskbar keeps the old: `ie4uinit.exe -show` makes it look
  again.
