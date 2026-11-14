# B-0069: M3: Every component the screens share looks as the UI-kit draws it

Domain: app-ui, copy, design
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none

## Goal

The theme, the type and the shared components are the pages', so each flow after it only assembles them.

## Done when

The theme and the type follow the pages; F1, F2, F6, F12, F13, F18 and F19 exist in `lib/core/ui/` with
goldens in four themes; the rail is K2's.

## Depends on

Nothing; `tokens-sync` and `icons-sync` run first.

## Cards

- B-0018 The theme still carries Figma's light overlay, its container shadows and the yellow selection
- B-0019 The app's type is the old header ramp, where the pages have one role scale
- B-0054 A copy is confirmed by a toast, and the toast kinds are info, warning and danger
- B-0060 The rail still expands to 140 with labels, where the design's rail is 76 icons with tooltips
- B-0105 Buttons in six types and six states, compact, and «copied»
- B-0106 Fields in five types and seven states, with a compact search
- B-0107 The sheet, the drawer and the dialog, with their motion
- B-0108 The menu, the settings group, the segmented control and the step indicator
- B-0055 The ink test measures only the glyphs a role names
- B-0056 Some icon vectors fill by the even-odd rule
- B-0061 Home screen tests build the database class more than once
- B-0051 The app's strings say what the pages said before their copy rounds
- B-0205 A selected row's hover and pressed do not follow PICKED, and it has no check
- B-0212 Interactive states change in 140 ms, where F1 gives 200
- B-0213 The phone's top bar is 76 high, where K1 draws 56
- B-0214 An icon-only button has no accessible name
- B-0109 The pages draw a provider's announcement in the app's inbox, and its switch in Settings
- B-0195 Protocols are told apart without a colour each

## Done, 2026-11-11

Every card of the milestone is closed; the items that need an administrator moved to M12 (the person, 2026-11-11).
