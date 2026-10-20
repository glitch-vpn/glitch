# B-0012: Keep the UI built against the old Figma file as a reference, out of the tree

Domain: app-ui, design
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the uncommitted work's analysis (W8–W13, W15, W17)
Related: B-0002 to B-0011

## What happens

The uncommitted work rebuilds the main screen, the server picker, the advanced table, the add-config
stepper, the desktop settings and the gallery against the Figma redesign of 31 Aug 2026. All of it is
green, but the source of truth is now the Claude Design pages, which contradict much of it: the
spacing scale, the separators, the sheet's blur, the drawer's width, the icon sizes, where the mode
control lives, the labels. Its Flutter traps and its decisions were written into the domain files and
these cards on 2026-10-20; its old Figma measurements were thrown away, by the person's word.

## What should happen

After B-0002 to B-0011 have taken what lands, keep the rest as a reference outside the working tree —
a branch, or `git diff > wip.patch` with the untracked files — and clean the tree. Keep from it, as
behaviour to rebuild against the pages: `SessionStatusBar`'s wiring (which numbers come from where,
the clock read by the screen); the `info` destination's `ConnectionInfoScreen` until connection info
is redrawn (B-0040); the picker's `SelectionTarget` / `PickerStep` state and its sort and search
rules; `AddConfigController`, `addSubscription` returning the new id, the add flow's state machine and
the paste field's privacy flags; the custom-hosts validation and `asis` stored as unset. Its own
consolidation notes — one detail-entry widget, one deadline-wording switch — die with it.

## Notes

The width-named golden images it deleted belong to `HEAD` until B-0009 lands.

## The reference, 2026-10-20

The whole uncommitted tree is the branch `wip/old-figma-ui` (`1cac97e`), checked file for file
against the working copy before anything landed. Two units built from it wait on branches of their
own: `parked/B-0004-last-use` and `parked/B-0007-slot-formats`. What remains is to clean the main
checkout's working copy back to `oss`, which only the person can approve, since it deletes files git
does not track.
