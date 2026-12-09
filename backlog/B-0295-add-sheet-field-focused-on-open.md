# B-0295: A text field draws its focus ring without the keyboard

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-27, the person, on the phone and on Windows
Related: B-0287
Milestone: B-0071 (M5)

## What happens

The add stepper opens with its field focused (`GlitchInitialFocus`), and `GlitchField` draws its focus
ring on any focus, so the sheet opens with a lit field on the phone and the desktop; a tap or a click in
a field lights it too. B-0287 made every control's ring follow `GlitchFocusVisibility` but left the
field, and its phone walk took the field's ring for F6's focused state.

## What should happen

B-0287's rule holds for the field as for every control: the focus ring shows only after keyboard
navigation (Tab, arrows), never from opening a container, a tap or a click. Focus itself still starts in
the field when the stepper opens, so typing or pasting goes straight in.

## Done

1b9db8e5, 0db25c0c, 792eafd1: `GlitchField` sits inside `GlitchKeyboardFocus`, so its accent border and
ring show only after keyboard navigation; focus still starts in the field when a container opens. No
other control drew a focus look outside the rule. Walked on Windows (open with +, click, Shift-Tab,
click) and on d3c7fce1 (open, tap in the field, tap in the picker's search): no ring except after Tab.
The field goldens draw F6's focused state as the keyboard reaches it; the app picker and the routing
import goldens are redrawn with the field at rest. core, features and golden suites green (1006).
