# B-0287: The focus ring shows on a click or a tap, not only after keyboard navigation

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-27, the person, on Windows and on the phone
Related: B-0268
Milestone: B-0071 (M5)

## What happens

Focus rings appear all over the app on ordinary use, on Windows and on the phone. `KeyboardFocus`
(`lib/core/ui/keyboard_focus.dart`) draws the ring when `FocusManager.instance.highlightMode` is
`traditional`, which Flutter also sets after a mouse click (it means «the last input was not touch»), so
every click on Windows lights a ring. On the phone the last input is touch, so other paths draw it too —
to be found (the text field draws its ring whenever it has focus; a wrapper may check focus without the
input mode; something may request focus programmatically).

## What should happen

The ring is a keyboard affordance, as `:focus-visible`: it appears after Tab, arrows or another
navigation key and goes at the next pointer or touch input; one shared «focus visible» signal in
`keyboard_focus.dart` that every control reads. A click or a tap never draws it, on any platform. A text
field keeps the active look F6 draws for a focused field (that is its state, not the keyboard ring) —
confirm against F6 which of the two the person is seeing.

## Done on Windows

77037534: `GlitchFocusVisibility` turns on at a navigation key and off at any pointer or touch down;
every `GlitchKeyboardFocus` ring reads it; programmatic focus shows none; the F6 text field keeps its
focused look (a state, as F6 draws it). Walked on Windows with real clicks and Tab. The phone is not
walked yet: what draws the rings the person sees there is still to be confirmed on the device.

## Done

Walked on d3c7fce1 with 77037534 (taps through Marionette and `adb input tap`): home, the picker, a
provider list and its search, server rows, the add stepper and its field, the scanner, settings with its
selects, segmented controls, toggles and expand rows, Info and the bell. No tap draws a ring. The one
focus look is the add sheet's field, which the sheet focuses on opening — F6's focused state. The green
borders are the selected and valid states, the connect button's outline is the visor's hairline.
