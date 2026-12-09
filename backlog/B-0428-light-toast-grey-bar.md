# B-0428: A grey bar shows behind the toast's top edge in the light themes — not confirmed

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-14, M9's B-0425 golden read (`settings_updates_toast_{own,provider}_mobile_light.png`)
Milestone: B-0401 (M9)

## What happens

In the light phone goldens a grey bar stands behind the toast's top edge; the dark ones do not show it.

## What should happen

The toast sits on the page as F8 draws it, in every theme.

## Notes

Check whether it is the toast's shadow (F8: `0 8px 20px overlay-inv`) drawn as a hard slab — the M8 golden read
saw a hard-edged shadow under a toast too — or the harness's status bar area.

## Done

aa7d0dcc and e6470ab9: the app drew F8 right; `flutter_test` sets `debugDisableShadows`, so every golden drew
shadows as hard slabs, grey on the light page. `pumpScreen` now turns blurred shadows on; 32 goldens redrawn.
