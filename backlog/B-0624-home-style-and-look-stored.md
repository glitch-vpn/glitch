# B-0624: Home's style and the connect button's look are stored choices

Domain: data
Kind: idea
Weight: gets in the way
Found: 2026-12-02, the coordinator, splitting the build of B-0618
Related: B-0618, B-0625, B-0626, B-0627

## What happens

Home's layout is chosen by `app_settings.play_home` (a switch) and the Advanced mode; the connect
button's look by Reduce motion (`connect_look_provider.dart`).

## Card
Goal: The app stores Home's style (Button, List, Table) and the connect button's look (Glitch Dog, Power
Comet) as settings of their own, with the defaults K43 names, for the shell and Settings to read.
Out of scope: any screen; the shell's layout and Info tab (B-0626); the Settings rows (B-0625); how a
look draws (B-0627).
Domains: data — `app_settings`: `home_style` (text enum, default Button) in place of `play_home`, which
goes (delete rather than deprecate; nothing is released, so the schema step drops it and no value
carries over); `connect_look` (text enum, nullable: null means the platform's default — Power Comet on
the TV, Glitch Dog elsewhere). `AppPreferences` gains both; `SettingsRepository` gains their setters; a
provider resolves the look in force (stored, else the platform's default). `desktopAdvanced` stays the
usage mode, read as it is.
Contract: `AppPreferences.homeStyle` (`HomeStyle { button, list, table }`), `AppPreferences.connectLook`
(`ConnectLookChoice? { glitchDog, powerComet }`), `SettingsRepository.setHomeStyle` /
`setConnectLook`, and the providers the shell and Settings read. Table is offered on the desktop only;
a stored Table read on another shell reads as Button.
Design: K43 (`design/cross-platform/cards/K43-home-style.rules.md`).
Copy: none.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: schema v41 with the drift_dev dumps, steps and migration test (CLAUDE.md, *A build does not
run what it did not generate*); tests for the defaults, the setters, the TV's default look and Table on a
non-desktop shell; every reader of `playHome` moved to `homeStyle == list` in the same change, so the
app behaves as today; `flutter analyze` clean; areas `--check` and the area tests pass;
`docs/map/data.md` names the two settings.
Base: oss at 24efe595f

## Done
7b181ada6, 3dad58971, b3aed72b8 — schema 41: `app_settings.home_style` (Button by default) in place of
`play_home`, and `connect_look` (null: Power Comet on the TV, Glitch Dog elsewhere);
`homeStyleProvider` reads a stored Table as Button off the desktop; `connectLookChoiceProvider` beside
`connectLookProvider`. Home with Play's gate and its Settings row read «is it List»; nothing else draws
differently yet.

## Cost
- domain-dev, Sonnet, the type's effort: 178k tokens, 76 tool calls, 16 min with its review round.
- domain-reviewer, Opus, xhigh: 165k tokens, 56 tool calls, 11 min; no blocking findings, two fixed.
- Whole suite at the merge: 7519 passed.
