# B-0020: The shell's depth is a setting in Settings, «Standard / Advanced»

Domain: app-ui, copy
Kind: debt
Weight: gets in the way
Found: 2026-10-19, the design review (`design/cross-platform/kit-shell.jsx`)
Related: B-0009
Milestone: B-0072 (M6)
Depends on: B-0122
Size: M, with B-0059

## What happens

The Figma redesign put a `mode-toggler` in the desktop top bar, labelled SIMPLE / PRO, and the
uncommitted work built it there. The pages move it out of the top bar into Settings as «Обычный /
Продвинутый», in English «Standard / Advanced». On the phone the same setting changes only how deep
Routing and DNS go.

## What should happen

A Settings row on every platform, with the copy approved through the `copywriter`: on a desktop it
switches the shell and the window's frame; on the phone it switches Routing and DNS between their two
depths. The top bar has no mode control.

## Scope, 2026-10-20

It lands with B-0059 as K14's General tab: Mode, Engine, Language, Theme, Interface scale.

2026-11-05, the B-0340 walk: `SettingsRepository.setDesktopAdvanced` has no caller in `lib/` (since 805bfe14,
cc80f33b), so a user cannot reach the simple desktop shell at all.
