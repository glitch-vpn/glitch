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

## Decision, 2026-12-14 (the person)
No toast lies on the desktop window's header: every toast stands under it, as F8 draws it (16 under the 40 header),
also where that covers a screen's tabs. A click on the toast is the toast's — nothing under it gets it — and a click
beside its card is not the toast's. A toast in the way is closed with its ×, or leaves on its own after its time.
Weighed: right; desktop toasts behave so in Windows' own notifications, VS Code and Slack — a visible card takes the
clicks on it and passes none through, which would land on something the user cannot see — and the header is where the
window itself is driven (its drag area, minimise and close, + and the bell), so covering it blocks the window, while
covering a screen's tabs costs three seconds or one click. The toast's time counts only while the window is in front
(q175), so it is never spent unseen. What it changes: nothing new to draw; B-0187 already puts every app toast under
the header, and its last round checks that the toast's layer takes no click beside the card.

## Notes
Where a click lands outside the toast's card but inside its row is not yet measured: if the toast's layer takes it, that
part is a defect whatever the decision.

## Done

Built in B-0187's pull request: every desktop app toast stands under the header, and a test proves a click beside a
toast's card reaches the control under it while a click on the card stays the toast's.
