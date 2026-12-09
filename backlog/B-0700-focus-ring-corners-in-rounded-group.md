# B-0700: The focus ring is square inside a rounded group

Domain: design, app-ui
Kind: defect
Weight: cosmetic
Found: 2026-12-09, the B-0186 designer (RM5)
Related: B-0699

## What happens
F19's focus ring is drawn as a square inside a group whose corners are rounded, so on the first or the last row of the
group its corners are cut off (seen on RM5).

## What should happen
On a first or last row the ring follows the group's corner radius, in the kit and in the built widget.
