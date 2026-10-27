# B-0288: Several controls show no focus ring when reached by the keyboard

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-27, B-0287
Related: B-0287, B-0268
Milestone: B-0072 (M6)

## What happens

`GlitchToggle` and `GlitchCheckbox` have no `GlitchKeyboardFocus`, though the UI-kit draws a `focus` state
for them; the side rail items, the top bar and window buttons, `connect_button.dart`, `servers_table.dart`
rows and `supported_formats.dart` use bare `InkWell`/`GestureDetector`, so Tab reaches them (or not)
without a ring (F1). The F1 ring finder is hand-rolled in four test files (`glitch_button_test.dart`,
`glitch_segmented_test.dart`, `connect_button_test.dart`, `keyboard_focus_test.dart`), and the
process-wide `GlitchFocusVisibility` is not yet described in `docs/code-style.md`.

## What should happen

Every focusable control goes through `GlitchKeyboardFocus` and draws its kit's focus look after keyboard
navigation only; one ring finder in `test/support/`; `docs/code-style.md` names the focus-visibility
signal where it covers app-wide facts.
