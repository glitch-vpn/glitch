# B-0476: The add-config sheet overflows in landscape with the keyboard up

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-16, the phone walk of B-0155 (qa), d3c7fce1 in landscape, oss 17e1fcc0
Related: none

## What happens

On a phone in landscape, opening «Добавить конфигурацию» with the keyboard up hides the field and draws
the «BOTTOM OVERFLOWED BY 1.5 PIXELS» stripe under the «Добавить» button. Seen on a screenshot; nothing
reached `get-logs` or logcat. Not compared with an earlier commit.

## What should happen

The sheet scrolls, or shrinks to what the keyboard leaves, and the field stays visible above it, in
both orientations.

## How to see it

Turn the phone to landscape, open the add-config sheet, and focus the field.

2026-11-23: another agent's branch (`b-0476-add-config-landscape-overflow`) was reviewed and not merged:
it builds a second scroll mechanism under every `GlitchSheet` (a custom render object scrolled by a raw
`Listener`: no fling, no mouse wheel, no scroll semantics, its own `showOnScreen`, a second copy of the
bottom fade), and its 254 keyboard test passes on oss. The direction for the fix: the sheet's header and
footer as slivers in one real scroll view, which makes a shared container scroll its header away — that
goes to the design first.
