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

## Done

b22f03d1: every control Tab reaches draws its ring after the keyboard only — `GlitchSurface` carries the ring
(inside, outside on the rail toggle and the bottom bar, none where a control draws its own),
`GlitchTapTarget` replaces the `GestureDetector`s Tab never reached (checkbox rows, the routing group
toggle, rule rows, the scale stops, the table's group heads, the formats toggle), the rail, window
buttons and the connect visor ring through `GlitchKeyboardFocus`, and a row holding a ⋮ rings only while
it is itself focused. Walked on Windows with real Tab and clicks across the top bar, rail, home table,
connect, the add drawer, the provider list, a dialog, the options menu, Settings and Routing. Left:
B-0299 (Settings past the lazy list's edge), B-0300 (two rings the design has not drawn).
