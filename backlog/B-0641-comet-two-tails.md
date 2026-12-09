# B-0641: Power Comet's connected orbit sometimes draws two tails

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-03, the person, on the phone (`app.glitch.vpn.debug`, a debug build of 6cf186eda)
Related: B-0620

## What happens

While connected, the green comet circling Power Comet now and then shows two tails instead of one, mostly
when the comet is between about 300° and 30° (around 12 o'clock, where a lap starts).

## What should happen

One tail behind the head at every angle, as K40 draws it.

## How to see it

Phone, Power Comet, Reduce motion off, connected: watch the orbit pass 12 o'clock.

## Notes

Suspected: the tail's arc or its gradient across the 0°/360° seam.

## Card
Goal: the connected orbit draws one tail behind the head at every angle.
Out of scope: the connecting comet's lap unless it has the same fault; the glitch over the button.
Domains: app-ui — `lib/core/ui/connect_looks/power_comet_look.dart`.
Contract: none.
Design: K40 (Power Comet's comet and its orbit).
Copy: none.
Flows: the sections `dart run tool/areas.dart --files <changed files>` names.
Done when: a test paints the orbit at angles across the seam (e.g. 300°, 350°, 0°, 10°, 30°) and finds one
tail (it fails before the fix); the connecting lap checked the same way; named tests and goldens pass;
`flutter analyze` clean; `tool/merge_task.dart <branch> --dry-run` passes.
Base: oss at 7ae444bab

## Done
e372b3952 — the tail's `SweepGradient` started at a negative angle whenever the tail crossed three o'clock, and the stretch below zero was clamped to full green: a solid arc beside the fade read as a second tail. The gradient is now rotated instead; the connecting lap had the same fault. A pixel test reads the ring at angles across the seam.

## Cost
- fullstack, Sonnet: 121k tokens, 40 tool calls, 7 min; the coordinator put the test into its area.
