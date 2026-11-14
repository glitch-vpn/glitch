# B-0437: The focus ring on a server's options is cut by the row below

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-14, the person's walk of the desktop app (M9, B-0401)
Related: B-0401

## What happens

In the advanced servers table, the keyboard focus ring on a row's options button is drawn under the next row, which cuts its lower edge.

## What should happen

The focus ring is whole on every side, above the neighbouring rows.

## How to see it

Windows, advanced shell: Tab to a server row's options button.

## Evidence

The person's report, 2026-11-14.

## Notes

## Done

0c733d47, f99dd162: a ⋮ trigger's focus ring is drawn in the overlay above the rows, cut to its scroll view's viewport. Pinned by widget tests; the walk could not drive Tab from outside the window, so a real Tab and wheel scroll is on the person's checklist.
