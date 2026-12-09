# B-0254: Three small differences between the home and SS1/SM1

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-10-26, the build of B-0252 (K9 and the connected mascot)
Related: B-0252, B-0052

## What happens

- K9's location line shows the live node's name; the pages draw a place, «Amsterdam, Netherlands». The
  app holds a server's name and country code and has no country names in any language. Settled by q35:
  K9 keeps the server's name, so no country names are added.
- The idle mascot's dog is drawn in `border` (grey); F4 and SS1/SM1 draw it in `accent-bg-blue` with a
  `border` outline.
- The phone home draws an extra connect-action button beside the navigation pill, which SM1 does not.

## What should happen

The idle dog in its tokens and the extra button removed — each with the goldens it moves. (The country
names of the first bullet are not wanted: q35.)

## Done

477aafe..1d4c8c0: the idle, connecting and error dogs drawn in their fills with the `border` outline
through one widget, as F4 and `CONNECT_LOOK` draw them; the phone's extra connect button is gone. K9
keeps the server's name (q35). Not walked live.
