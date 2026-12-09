---
name: goldens
description: Glitch's golden images — the matrix of shells and themes, the harness every golden pumps through, the traps that hang or freeze a pump, when an image may be redrawn and by whom, and reading every image before it is committed. Load it when a golden test fails, after a change that moves a layout, a token or a string, before writing a new golden, and before committing a changed PNG under test/golden/goldens.
---

# Goldens

`flutter test test/golden` compares the suites in `test/golden/` against the images in
`test/golden/goldens/`. A failed comparison leaves what moved in `test/golden/failures/`, which git
ignores. Goldens are how the design is verified, so UI work ships with them: a screen without its
goldens is not delivered.

## The matrix

Each screen is drawn in every shell — the phone at 390×844, the simple desktop at 744×730, the advanced
desktop at 1180×730 — in two themes, DarkTheme and Light Neutral. Light Rose and Light Cyan share Light
Neutral's structure, and `test/core/theme/tokens_test.dart` asserts every token resolves in all four,
which covers them without more images.

A screen golden takes its sizes and themes from the harness, never from literals
(`docs/code-style.md` §5.6): `goldenVariants` for the themes, and `goldenShells` for the frames,
passed to `pumpScreen` as `mode:`, which also puts the shell's `ShellModeScope` above the subject. A
component golden that needs a tighter frame names its size and still iterates the themes. An image is
named for its subject, its shell (`mobile`, `simple`, `advanced`) and its variant
(`<subject>_<shell>_<variant>.png`).

## The harness

Every golden pumps through `pumpScreen` in `test/support/pump_screen.dart`. It loads the fonts from
`FontManifest.json` — without that, text renders as boxes and every golden compares nothing — sets the
size and the theme, and settles. Pump fixed data: no clock, no random, no network, no measured ping. A
widget never reads the clock; the caller passes the moment, so an image does not expire
(`docs/code-style.md` §3.4).

## Traps

- **`settle` and `tickersEnabled` mean different things** (`docs/code-style.md` §5.4). A screen with an
  animation that never ends — the mascot, a loader — hangs `pumpAndSettle`: pump with
  `settle: false`. A test that drives something needs `tickersEnabled: true`, or the ripple or the
  `AnimatedContainer` freezes wherever the frame caught it. Either flag carries its reason beside it.
- **Riverpod schedules widget rebuilds on a ticker.** Under muted tickers every async provider stays
  loading for the whole test, so a screen that waits on one never draws its data. Run tickers for it —
  and then `pumpAndSettle` cannot be used, since the mascot and the loaders never stop: pump a
  bounded number of frames instead.
- **A pointer left over the mascot keeps it moving.** Its hover (F4's frame cycle) repeats for as long
  as the pointer stays, so a test that clicks or hovers the mascot and then calls `pumpAndSettle`
  never returns: pump a bounded time after the click.
- **A golden cannot see some properties** — a body paying the status inset twice, a label that fits
  only because its type shrank, an icon's ink. A test for one of those says so in its opening comment
  (`docs/code-style.md` §5.5).
- **`flutter_test` draws every shadow as a hard slab** (`debugDisableShadows`): `pumpScreen` turns blurred
  shadows back on for the tree it pumps, so a golden pumped any other way shows a toast or a pill with a
  grey block under it — pump through the harness.
- **On Windows the suite runs four files at once.** The cap and why it is that wide are in
  `docs/map/app-ui.md`, *Tests*.
- Images are drawn on Windows, with the machine in Central European time (`Central Europe Standard
  Time`). Skia draws text differently on each platform, and a screen that prints a time prints it in the
  machine's zone, so an image drawn under another system or zone fails. CI's goldens job runs on a
  Windows runner and sets that zone first (`.github/workflows/ci.yml`).

## Redrawing

Redraw only when the design moved the image: never to make a failure pass.

```sh
flutter test --update-goldens test/golden/<suite>_golden_test.dart
```

Name the suites the change moved rather than redrawing the whole folder. In a tree another agent is
writing, never redraw: a screen golden holds the bar, the rail, the rows and the sheet at once, and an
image redrawn mid-flight bakes the neighbour's half-finished work into it. The pull request's own
builder redraws an image CI reports moved, and looks at every image it redraws (the `task` skill,
*The pull request*).

The design index maps each golden to the frame it draws (`design/views/index.json`), so a golden added,
deleted or renamed is followed in the same commit by `python -I tool/design/design_index.py`; CI's
no-diff check fails on a stale index. A changed string or a taller section moves goldens beyond the
builder's frames — every image that shows the string, and the pages scrolled past it (About, Licences).
Those are redrawn the same way, by that pull request's builder, when CI reports them moved.

Every PNG that changed is opened and looked at, in both themes, before it is committed: an image
redrawn without being read is a test that has stopped asking anything. Look for the layout rules in the
`glitch-design-system` skill's «Review rules», not only for whether the content is there.
