# B-0620: Power Comet's comet turns again, and finishes its lap before Connected

Domain: design, app-ui
Kind: idea
Weight: cosmetic
Found: 2026-12-02, the person
Related: B-0599, B-0618

## What happens

The Orbit power button (K40) is flat and still in every state since B-0599: the comet that ran around
its ring was removed when the button stood only under Reduce motion. Before that, the switch from
Connecting to Connected was jerky: the comet showed for a fraction of a second and was replaced by the
Connected ring.

## What should happen

The person, 2026-12-02: as the «Power Comet» look of the connect button (B-0618), outside Reduce motion
the comet runs again while connecting; on Connecting → Connected it flies on around the ring to its
starting point, and only then does the ring turn Connected. The point is that the motion completes, as a
loading bar runs on to 100 %; the comet speeds up to close the lap quickly, so Connected is not held back.
Under Reduce motion nothing moves.

## Notes

The comet's earlier drawing and the rejected stepped versions are in K40's rules and the
glitch-design-system digest (`areas/shell.md`, *Motion and cost of a frame*). The smooth comet was
rejected for the mode only, where it cost a frame per vsync.

The person reviewed the first round (q75, 2026-12-02: «в анимированном режиме коннектед можно как-то
интереснее сделать, предложи несколько вариантов») and under Reduce motion asked for the plain yellow
ring with no comet. The person chose «Импульс» for the Connected moment (q76, 2026-12-02): the contour comes in over 100 ms and
one flat 2 px ring moves 12 px out and fades over 400 ms. They added: «Но я еще просил сделать интересный
idle для connected стейта» — the coordinator had read q75 as the moment of arrival only; what was asked
is also the connected state itself, at rest, outside Reduce motion.

The person chose the connected idle (q77, 2026-12-02): «Орбита», noting «Объединил бы орбиту и сбой» — the
slow green orbit with the rare brand glitch over it.
The design is approved and merged (599e38b4a); the variants not taken play in
`design/explorations/B-0620-power-comet-connected-arrival.html` and `-connected-idle.html`.

## Card
Goal: Power Comet moves as K40 draws it, outside Reduce motion: the comet laps while connecting and
reconnecting, arrives at Connected with Импульс, and while connected a slow green comet orbits with the
brand glitch over the button every 6–9 s; under Reduce motion the plain contour in the state's colour,
no comet.
Out of scope: Glitch Dog; Play (B-0619); what a tap does while connecting (B-0610).
Domains: app-ui — `lib/core/ui/connect_looks/power_comet_look.dart` within the `ConnectLook` contract
(its `still` and `reconnecting`, B-0627 and B-0630); the motion numbers go into `GlitchMotion` as tokens
(the lap, the closing curve, the idle lap, the glitch's steps), the glitch through the art the logo and
the dog already use; error and disconnect mid-lap fade the comet where it stands.
Contract: `ConnectLook` / `ConnectLookState` (`still`, `reconnecting`, `drawnPhase`).
Design: K40 (`K40-reduce-motion.jsx`, `K40-power-comet-motion.jsx`: COMET, the arrival, the idle), frames
SM39–SM44, the reconnecting frames with a running comet; approved 2026-12-02 B-0620. The pages win.
Copy: none.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: tests drive each phase on a fake clock (lap, arrival within its bound, idle orbit and glitch
timing, error and disconnect mid-lap) and show nothing ticks under Reduce motion; the controllers follow
code-style §1.5 (`AnimationBehavior.preserve` where they time); goldens of the key frames the design
names, looked at; `flutter analyze` clean; areas `--check` and the named tests outside `test/golden`
pass; `dart run tool/merge_task.dart <branch> --dry-run` passes; the frame cost measured on the phone.
Base: oss at the commit this card lands on

## Done
b2e47f779, dcccfa316 — `PowerCometLook` runs the comet while connecting and reconnecting, arrives with
Импульс, and while connected orbits slowly with the brand glitch over the button every 6–9 s; nothing
runs under Reduce motion; the numbers are `GlitchMotion` tokens; the orbit ticks on a 33 ms timer, below
vsync. The glitch is painted in the look from the design's steps, not through `GlitchAnimator`, which
rasterises SVG art. Walked on the phone (2026-12-02, profile build): the lap, Impulse, the 12 s orbit and the glitch every 7–8 s as drawn; the orbit adds about 31 repaints a second and 14 % of a core over an idle Home, whose own 60 frames a second are B-0638. Under Reduce motion the ring is plain yellow while connecting and plain green once connected (the person, q79, 2026-12-03).

## Cost
- designer, Opus: four rounds (motion, arrivals, idles, the chosen idle and the live pages).
- domain-dev, Sonnet: 223k tokens, 74 tool calls, 20 min; the coordinator put a test into an area.
