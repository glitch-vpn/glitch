# B-0512: Logs and the request inspector keep as many lines as the user sets, and write to a file

Domain: app-ui, data, vpn, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-18, the person, while timing Windows' connect (B-0509)
Related: B-0509

## What happens

Logs (K23) keeps the newest lines in memory only, 2000 since 2026-11-18 (500 before); the request
inspector keeps the newest 100 connection events. Neither can be kept longer, written to a file while it
runs, or saved from the screen to a file: a connect timed by hand fell out of the ring before it was shared.

## What should happen

The person, 2026-11-18, for Logs and the request inspector alike:
1. The number of lines the screen holds is a setting on the screen, editable.
2. Recording to a file: once switched on, every line goes to a file, non-stop, until recording is switched
   off; the screen still holds only its setting's number.
3. Saving what the screen holds to a file.

## Decided (the person, 2026-11-18)

- Recording: a «Record» button on the screen opens a drawer where the user picks the file (folder and
  name, or one path) and whether the lines are filtered (redacted the way Share redacts). Recording lasts
  the session: a restart does not resume it.
- Once recording, «Record» reads «Stop». Stop asks for confirmation in a dialog; once confirmed, a toast
  says the recording stopped, with an action that opens the file's folder.
- The same for the request inspector.
- «Filtered» is on by default.
- The default file is `glitch-vpn-<date>-<time>.log`: in Downloads on Windows, and on Android wherever
  the system's save dialog puts it. The inspector's file needs a name of its own so the two recordings
  are not mixed up; `glitch-vpn-requests-<date>-<time>.log` is proposed, not yet confirmed.
- When it is taken, the design comes first: the frames are drawn before any copy or code. It waits
  in Later until then.

## Notes

- The plugin already bounds both rings and can mirror logs to a file:
  `GlitchVpnCore.configureLogging({maxLogLines, maxConnEvents, toFile})` (plugin `lib/glitch_vpn_core.dart`
  ~620). The app sets `maxLogLines` only; `toFile` writes to a temp file of the plugin's choosing.
- A rule stands in the way of 2 and 3 and has to be decided with the person first: «The plugin's file
  logging is never turned on, so a log never reaches a file» (`docs/map/vpn.md`, the log level's
  paragraph), held by `test/data/vpn/record_redaction_test.dart` («the plugin's file logging is never
  turned on»). Logs and inspector events carry host names, server addresses and the source addresses of
  connections; Share sends them only through `RecordRedactor`. A file the user asks for is theirs, but
  whether it is written raw or redacted, where it goes (a folder the user picks, the app's own), and
  whether recording survives a restart are the person's calls.
- The inspector's events are larger than log lines; a setting needs a ceiling for both.
- Needs copy (the setting, recording on and off, save) and frames next to K23 and the inspector on the
  pages.
