# B-0602: The Linux client on the Steam Deck, from its game mode and later from the quick access menu

Domain: platform, app-ui, release
Kind: idea
Weight: gets in the way
Found: 2026-11-30, the person
Related: B-0190, B-0603, B-0469, B-0579
Milestone: v1 for the game-mode app, with B-0190; the Decky plugin after
Depends on: B-0190, B-0603

## What happens

There is no Linux client, so nothing runs on a Steam Deck.

## What should happen

The person, 2026-11-30: a client for the Steam Deck. The first version is the app started from game
mode; a plugin in the quick access menu (the «…» button, where Decky's plugins live) comes later.

- **First version.** The Linux build (B-0190) packaged as an AppImage (B-0603), added to Steam as a
  non-Steam game and run full screen under gamescope. It wears the TV shell, which is made for a
  D-pad, OK and Back: Steam Input's controller layout gives the arrows, A as Enter and B as Escape.
  Reduce motion's decision applies as on any weak device.
- **SteamOS.** The root file system is read-only and an update can reset `/etc`, so the helper's
  service has to be installed somewhere that survives updates, or be put back by the app; checked after
  every SteamOS update.
- **Later, the Decky plugin.** A small TypeScript/React front end with a Python back end, in a repository
  of its own: status, connect, disconnect, and a choice among the servers the app last handed the
  helper. It talks only to the helper, so it needs no Dart without a UI; subscriptions refresh when the
  app runs. A headless Dart build of the data layer is the alternative only if the plugin must do more.

## How to see it

The person's Steam Deck, game mode and desktop mode.
