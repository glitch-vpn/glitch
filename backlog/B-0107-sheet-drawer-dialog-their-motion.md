# B-0107: The sheet, the drawer and the dialog, with their motion

Domain: app-ui
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0069 (M3)
Depends on: B-0018
Size: M

## What happens

Screens open in `showDialog` and the platform's own sheets.

## What should happen

F6 sheet, F12 drawer, F13 dialog and F14's motion in `lib/core/ui/`, with goldens.

## Card
Goal: F6 sheet, F12 drawer and F13 dialog in `lib/core/ui/`, with F14's motion; `glitch_modal.dart` and
every `showDialog` or platform sheet move to them.
Out of scope: What any sheet or drawer holds (M4-M6).
Domains: app-ui (`lib/core/ui/`, `glitch_modal.dart` and its callers).
Contract: none.
Design: UI-kit F6, F12, F13, F14 and their replicas in `system.jsx`; the container per shell is in
`docs/map/app-ui.md`. The pages win.
Copy: none.
Flows: UC-02.
Done when: goldens of each container in each shell it lives in; a widget test of each close gesture
(×, Esc, scrim, swipe, Back); `flutter analyze` clean; `flutter test test/core test/app test/features`
green; screen goldens run and listed, not redrawn.
Base: oss at the commit that added this section.

## Done

4c30903, 1b554e6, integrated with B-0060 (eb6c6f8 to b932f9f), goldens f570354's successor. Reviewed by a domain reviewer each, findings fixed before the merge; the goldens of every screen they moved were read before commit.
