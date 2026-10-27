# B-0295: The add sheet opens with its field drawn focused

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-27, the person, on the phone and on Windows
Related: B-0287
Milestone: B-0071 (M5)

## What happens

Opening the add stepper (a subscription or a config) puts focus on its field (`GlitchInitialFocus`), and
`GlitchField` draws its focused ring, so the sheet opens with a lit field on the phone and the desktop.
AS1 and AM1 draw the field at rest. B-0287's phone walk read it as F6's focused state; the frames say
otherwise.

## What should happen

The stepper opens with nothing drawn focused, as AS1 and AM1 draw it: focus rests on the container's own
node, as K10 and K11 do (`GlitchPanelContent.focusesField` false), so Esc still closes it, the phone's
keyboard stays down, and the field takes focus, with its ring, when it is tapped, clicked or reached by
Tab. The other entry points that open the stepper on an empty field (a paste, the QR scanner's result)
keep what they do now.
