# B-0597: Connect is one control with interchangeable looks, so a seasonal mascot is one new look

Domain: app-ui
Kind: idea
Weight: gets in the way
Found: 2026-11-30, the person, on B-0579's power button
Related: B-0579, B-0578

## What happens

Connect on Home is two widgets that each carry the whole control. `ConnectButton` (the mascot, K32/K33,
F4) and `PowerButton` (Reduce motion's Orbit, K40) each hold their own tap and busy handling, hover and
press, keyboard and remote focus, screen-reader words and dimmed state, beside their own drawing;
`HomeConnect` picks one by `reduceMotionProvider`. Only `ConnectButton.tapWhile` and a few constants
are shared. A third mascot would copy that behaviour a third time.

## What should happen

The person, 2026-11-30: the mascot is to be replaceable later by another with its own animation — a
seasonal one for Halloween or New Year — so the structure has to make that cheap.

- **One control.** A single widget owns everything that is Connect's behaviour, whatever is drawn: what
  a tap does in each phase and that it does nothing while busy, hover and press, keyboard and remote
  focus (OK blocked while connecting, Back handled by the page as now), the screen-reader words
  (`accessibility.*`), the dimmed state, and the repaint isolation the drawing sits in.
- **A look draws, nothing else.** A look is given the phase and the control's state (hovered, pressed,
  focused, animate, the slot's size) and returns what to draw, owning its own animation. It says how
  big it is in a slot and whether it draws its own focus mark (the mascot's visor, K32) or takes F1's
  round ring (the Orbit, K40). The mascot and the Orbit are the first two looks; a look is an open
  type, so adding one touches no switch.
- **One place chooses.** A single provider says which look Connect wears. Today: the Orbit under Reduce
  motion, otherwise the mascot. A seasonal mascot later plugs in there and nowhere else, and Reduce
  motion keeps winning over it (the coordinator's default, to confirm with the person when the first
  seasonal mascot is designed).
- **A look keeps its things together.** Its drawing, its numbers and its assets sit with it, so a look
  is added or removed as a unit.

## Card

Goal: Connect on Home is one control that wears interchangeable looks — the mascot and the Orbit
today — chosen in one provider, so a seasonal mascot is one new look and a line in that provider.
Out of scope: drawing or choosing a seasonal mascot; any visual or behavioural change; the gallery
screens' own use of the mascot beyond keeping them compiling.
Domains: app-ui only.
Contract: the control, the look type, and the provider that picks the look, named in the domain's
words; `HomeConnect` and the TV hero draw the control with the provider's look.
Done when: every existing test and golden passes unchanged (no golden is redrawn: the refactor moves
no pixel), with two exceptions the review settled: the control's own repaint boundary may move the
Orbit's gradient by a few antialiased pixels, and the two goldens that drew a word the app never
shows on the visor (CONNECT on an error, «Connected» under focus) are drawn with the app's word;
each such image is read and named in the report; a test with a test-only look shows a new look receives each phase, hover, press and focus
and needs nothing else to work on Home; `docs/map/app-ui.md` says how a look is added and that
behaviour lives only in the control; `flutter analyze` clean; `dart run tool/areas.dart --check`;
the tests the areas tool lists.
Base: oss at the tip after B-0579 part 4 merges.
