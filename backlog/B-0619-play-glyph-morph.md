# B-0619: Play turns its glyph from play to stop with a short morph

Domain: design, app-ui
Kind: idea
Weight: cosmetic
Found: 2026-12-02, the person
Related: B-0605, B-0618, B-0620

## What happens

The Play button (K42) swaps its glyph at once. K42's rules and the design-system digest say nothing
moves in the button «in any state and any mode»; the person never said that (2026-12-02): under Reduce
motion nothing moves, outside it motion is allowed. The rule came from the Orbit's, which the person set
for Reduce motion only (B-0599, 2026-11-30), and was carried to every mode.

## What should happen

Outside Reduce motion the glyph morphs between play and stop (a triangle and a square, four points
each) in a short transition from the motion tokens; under Reduce motion it changes at once. The error
glyph (a break) crossfades rather than morphs. Built without a package: Flutter's `AnimatedIcons` has
no play-to-stop pair, and the glyph comes from the app's own icon font, so a small painter does it.

## Card
Goal: Outside Reduce motion, Play's glyph morphs between play and stop and its colour follows; under
Reduce motion nothing in the button moves.
Out of scope: the mascot and the Orbit (B-0618); a pulse or a loader on Play.
Domains: design first: K42's rules and the glitch-design-system digest (`areas/servers.md`, the Play
button) corrected to the person's rule; the morph drawn in K42 with its duration and curve from the
motion tokens. Then app-ui (`lib/core/ui/play_button.dart`), on a card of its own after the design.
Contract: none.
Design: K42 (LM1–LM11), K40; the pages win where they disagree.
Copy: none.
Flows: none yet.
Done when: K42 states the rule as the person gave it, the morph is drawn with its numbers, the digest
says the same, and the design index is regenerated.
Base: oss at a2fc84de5

## Decisions
The person, 2026-12-03, q83: the morph takes 200 ms on `GlitchMotion.stateCurve`; colours follow; the error's break fades in; under Reduce motion the glyph changes at once.
