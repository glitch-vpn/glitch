# B-0599: The Reduce motion power button drops its comet, its gradient ring and its glow

Domain: design, app-ui
Kind: idea
Weight: gets in the way
Found: 2026-11-30, the person, after B-0579's final walk
Related: B-0579, B-0597, B-0578

## What happens

Reduce motion's Orbit (K40, `OrbitLook`) shows a comet turning while connecting, closes in a
four-colour conic gradient when connected, and lights its centre with a radial glow in every state.

## What should happen

The person, 2026-11-30: remove the comet — in the in-between states (connecting, disconnecting) the
button is simply yellow, glyph and contour; connected is a plain green contour, not the gradient («a
gradient in the ring is LLM-smell»); and no gradient under the glyph either. Idle keeps its dim
contour and blue glyph; the error keeps its pink contour with the one break, without the glow. Nothing
in the button moves in any state.

## Card

Goal: the Orbit is a flat contour and glyph in the state's colour — dim and blue at rest, yellow while
connecting or disconnecting, green when connected, pink with its break on an error — with no comet, no
gradient ring and no glow.
Out of scope: the mascot look; the toggle; the still wordmark.
Domains: design — K40's states, rules and frames (SM27–SM30, SS19–SS22, SP14–SP17, TV87–TV92,
TB20–TB23), the rejected list; app-ui — `OrbitLook` without the comet's rotation, painter and
boundaries, the spectrum and the glow, its tests and goldens, and the domain file's and code style's
examples that name the comet.
Done when: design drawn and the person shown it; `flutter analyze` clean; `dart run tool/areas.dart
--check`; the tests the areas tool lists; the Orbit's goldens redrawn and read, tagged with their
frames.
Base: oss at the tip.

## The person on the design, 2026-11-30

Approved (q36) as drawn in a08b8cd7: contour 4 on the large button and 3 on the medium; idle the dim
track and blue glyph, connecting and disconnecting `warning-mark`, connected `accent-green-fg`, error
`danger` with its break; only `bg` inside, nothing moving.

## Done

b8a71742. The Orbit is a flat contour and glyph in the state's colour, 4 on the large button and 3 on
the medium, with only `bg` inside and nothing moving; the comet, the spectrum and the glow are gone with
their code, tests and doc examples. The whole suite passed at the merge (7197 tests).

## Cost

A designer run and three builder rounds with two reviews, the last round folded with B-0595 and B-0601.
