# B-0517: A config link from outside opens the phone's panel on the TV

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-18, the builder of B-0469 slice 10, `lib/app/home_shell.dart` (`showAddConfig` with
`incoming` or `incomingServers`)
Related: B-0469

## What happens

On the TV shell, a config or subscription link handed to the app from outside (another app's share, a
deep link) still opens the phone's add panel, which the remote does not drive, where the shelf's add
tile now opens the TV's own flow (TV18–TV21).

## What should happen

A link from outside on the TV opens TV21, K7's step 2.2 on the TV, with Add holding the ring, the way a
typed link or an imported file reaches it.

## How to see it

On the stick: `adb shell am start -a android.intent.action.VIEW -d <a made-up config link>` into the
debug build.

## Evidence

`docs/map/app-ui.md` records the gap since slice 10 (B-0469).

## Notes

`pushTvAddConfig` (`lib/features/home/presentation/tv/tv_add_config.dart`) is the TV's entry; the
incoming path needs one that starts at TV21 with the text already read.

2026-11-18, the review of B-0469 slice 10: while TV18–TV21 are open, `pushTvAddConfig` registers its
flow in `openAddConfigProvider`, so `showAddConfig` takes the existing-flow branch
(`add_config_panel.dart:61-67`) and silently feeds the outside link into the TV's flow
(`confirmIncoming` or `fillIncomingServers`): no panel opens, and the next TV21 shows the outside
link's confirmation instead of what the user typed.
