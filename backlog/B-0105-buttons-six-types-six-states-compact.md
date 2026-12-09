# B-0105: Buttons in six types and six states, compact, and «copied»

Domain: app-ui
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0069 (M3)
Depends on: B-0018, B-0019
Size: M

## What happens

The app's buttons predate the UI-kit's F1.

## What should happen

F1 in `lib/core/ui/`: six types, six states, the compact size and the «copied» state, with goldens in
four themes.

## Card
Goal: F1 in `lib/core/ui/`: six types, six states, the compact size and the «copied» state; every caller
of the old button moves to it and the old one is deleted.
Out of scope: The toast (B-0054); screens' structure.
Domains: app-ui (`lib/core/ui/`, the callers of `glitch_button.dart` and `glitch_icon_button.dart`).
Contract: none.
Design: UI-kit F1 and its replica in `design/cross-platform/system.jsx`; sizes in the
`glitch-design-system` skill (40 control, 32 compact). The pages win.
Copy: none.
Flows: UC-01, UC-02.
Done when: a component golden of every type × state × size in four themes' two drawn variants;
`flutter analyze` clean; `flutter test test/core test/app test/features` green; screen goldens run and
their failures listed, not redrawn.
Base: oss at the commit that added this section.

## Done

aac8e69 to bf1aad5, integrated with B-0060 (eb6c6f8 to ddac283), goldens b0b29ba's successor. Reviewed by a domain reviewer each, findings fixed before the merge; the goldens of every screen they moved were read before commit.
