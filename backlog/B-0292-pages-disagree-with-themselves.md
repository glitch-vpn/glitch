# B-0292: The pages disagree with themselves in a few places

Domain: design
Kind: debt
Weight: cosmetic
Found: 2026-10-27, the design-system resync after B-0289
Milestone: B-0069 (M3)

## What happens

- F12's card (`tool/design/cards/f12.py`) calls replaced content with a back arrow «not on screens yet»,
  while SS4, SS5 (`ServerDrawer`, `ShareDrawer`) and AS12 (`DetailsDrawer`) draw it.
- Flow S on `Cross-platform app.dc.html` labels steps 6 and 7 (SM6, SM7) but `serverSteps` has rules for
  steps 1–5 only.
- K12's card says the mihomo Auto caption is «URL test»; its specimen (`kit-servers.jsx`) draws
  «URL test across all providers».
- F19's card says blocks are used on the phone, the popup and the desktop; `SettingsGroup`'s header and
  K13 say the desktop tabs have no block.
- F13's titles are questions («Stop adding?») where the Copy review rule says no questions in labels or
  titles; a confirmation's title is the standard exception and the rule should say so.
- `design/README.md`'s replica list leaves out F20 `CameraView`, the `app-input` field type and
  `SettingsGroupValueRow`.
- The README and the UI-kit say one geometry scale on every page; Extension New declares no
  `--spacing-*` or `--round-*`.

## What should happen

Each pair says one thing: the cards follow the frames that already draw the newer behaviour, flow S's
steps 6 and 7 carry their rules, the README lists every replica, and the Copy rule names the
confirmation title as its exception.

## Done

7080a8f3 and the pages: F12's card names SS4, SS5 and AS12 for replaced content, F19 says the desktop
tabs draw rows without a block, K12's rule reads «URL test across all providers», flow S's steps 6 and
7 carry rules, the README lists `CameraView`, `app-input` and `SettingsGroupValueRow`, every page
declares the same `--spacing-*` and `--round-*`, and the Copy rule (the design-system skill) names a
confirmation's title as its one question.
