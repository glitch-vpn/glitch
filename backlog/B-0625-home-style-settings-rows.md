# B-0625: Settings chooses Home's style and the connect button's look in a sheet or a drawer

Domain: app-ui, copy
Kind: idea
Weight: gets in the way
Found: 2026-12-02, the coordinator, splitting the build of B-0618
Related: B-0618, B-0624, B-0626, B-0627

## Card
Goal: Settings shows Home style and Connect button as value rows that open their thumbnail tiles in a
sheet on the phone and a drawer on the desktop, the TV choosing in place; the usage mode is the
«Advanced settings» switch. The Mode row and the «Server list on Home» row go.
Out of scope: what a style changes in the shell (B-0626); how a look draws, and Reduce motion's line
(B-0627).
Domains: app-ui — Settings › Interface and General on the phone, the desktop and the TV
(`settings_blocks.dart`, `desktop_settings.dart`, `settings_controls.dart` holds the Mode row,
`play_home_row.dart` goes, the TV's Interface list); the tile (96 wide, the picked ring, the pointer's
surface2) and the thumbnails of each Home and each look, drawn from tokens as K43 draws them, with
`--mascot-thumbnail-dog` carried into `lib/core/theme/` by the tokens-sync skill first. copy — delete
`settings.playHome.*` and `settings.mode.*` in all six locales once nothing reads them; the new keys are
merged (dcc5e49ef).
Contract: B-0624 — `homeStyleProvider`, `connectLookChoiceProvider`, `SettingsRepository.setHomeStyle` /
`setConnectLook`, `AppPreferences.desktopAdvanced` with its setter for the switch. Table is offered on
the desktop only; the Connect button row shows under Button and Table and hides under List.
Design: K43 (`design/cross-platform/cards/K43-home-style.jsx` and `.rules.md`), frames NM52–NM55,
NS17–NS20, NP37, TV119, TV120; the rule «A setting's own controls» (glitch-design-system, Review rules,
Layout). The pages win where they disagree.
Copy: none new.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: widget tests for each row, its sheet or drawer, a pick that applies and closes, the Connect
button row hidden under List, Table absent off the desktop, the TV's in-place choice and the switch;
goldens for NM52–NM55, NS17–NS20, NP37, TV119 and TV120 in the themes the goldens skill names, every
image looked at; `flutter analyze` clean; areas `--check` and the area tests pass.
Base: oss at the merge of B-0624

## Done
On the phone and the desktop: Home style and Connect button as value rows with their thumbnail tiles
(`lib/core/ui/thumbnails/`), one tile Mimic to app shares; the Advanced settings switch in place of the
Mode row; the «Server list on Home» row, the Mode panel and their strings deleted; `mascotThumbnailDog`
in the theme. The desktop's choices move inline, and the phone's theme, scale and mimic into sheets, on
B-0628. The TV's rows (TV119, TV120) are still to build.

## Cost
- domain-dev, Sonnet: 338k tokens, 128 tool calls, 20 min.
- domain-dev for the review round (one tile, the ring, the panels), Sonnet: 146k, 36 calls, 13 min.
- domain-dev for the merge check's goldens, Sonnet: 100k, 29 calls, 4 min; the design index waited on
  the coordinator's own K43 status line.
- Whole suite at the merge: 7540 passed.
