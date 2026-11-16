# B-0476: The add-config sheet overflows in landscape with the keyboard up

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-16, the phone walk of B-0155 (qa), d3c7fce1 in landscape, oss 3a615459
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
