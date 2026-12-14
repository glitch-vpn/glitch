# B-0717: A desktop toast stands over Settings' tab strip and takes the taps meant for it

Domain: design, app-ui
Kind: decision
Weight: gets in the way
Found: 2026-12-14, B-0187's walk in the virtual machine (B-0697)
Related: B-0187

## What happens
B-0187 put every desktop toast where F8 draws it, 16 under the window's 40 header (`DESKTOP_TOAST_BOX`). In Settings
that is over the tab strip: the launch-off toast (NS26) covers General, Connection and the next tabs, and a click on a
tab under it lands on the toast. The walk had to leave General through the side rail.

## What should happen
Waiting on the person: whether a desktop toast keeps F8's place over a screen's tab strip (it is gone in three seconds,
and its own × closes it), or stands below a screen's own head where the screen has one, or lets clicks outside its card
through to the tabs. NS26's frame draws it over General.

## Notes
Where a click lands outside the toast's card but inside its row is not yet measured: if the toast's layer takes it, that
part is a defect whatever the decision.
