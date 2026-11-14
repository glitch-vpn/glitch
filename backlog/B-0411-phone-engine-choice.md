# B-0411: The phone chooses its engine in Advanced

Domain: app-ui, design
Kind: idea
Weight: gets in the way
Found: 2026-11-14, the person
Related: B-0401
Milestone: B-0401 (M9)

## What happens

The desktop chooses its engine in Settings → Interface (`EngineControl`: Auto or one pinned engine, K14);
the phone has no engine control at all — the pages say so (`kit-settings-interface.jsx`, «The phone has no
engine control, so both engines' rows stand in the CONNECTION group») and `phone_settings.dart` never had
one, so the phone always runs Auto and shows both engines' balancer strategy rows.

## What should happen

The person, 2026-11-14: the phone gets the engine choice, in Advanced only, as the desktop has it (Auto, Xray,
Mihomo; an engine the build does not link is dimmed). Its balancer strategy rows then follow the choice the
way the desktop's do (`strategyEnginesShown`). The design draws the row first (K14/K15's phone specimens and
the NM frames of the phone's Advanced settings), then the code.

## How to see it

Phone, Settings in Advanced mode.

## Done

The Engine row and sheet in the phone's Advanced CONNECTION group, through the desktop's `setEngineMode`;
the strategy rows follow it; `engineName` is the one source of the engines' names (About's copies removed).
The phone settings goldens redrawn.
