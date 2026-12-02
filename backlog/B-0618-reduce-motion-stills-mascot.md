# B-0618: Reduce motion stills the mascot, and what stands on Home is a setting of its own

Domain: design, app-ui, data, copy
Kind: idea
Weight: gets in the way
Found: 2026-12-02, the person
Related: B-0599, B-0605, B-0611, B-0619

## What happens

Reduce motion (K40) does two things at once: it stills the GLITCH logo, and it swaps the mascot on Home
for the «Orbit» power button. The look of Connect is thus tied to the mode, and a user who wants the
mascot on a weak device, or the Orbit with motion, cannot have it.

## What should happen

The person, 2026-12-02: Reduce motion is right to still the logo, and it should treat the mascot the
same way — a still version of the mascot, not another button. Which visual stands on Home (the mascot
or the Orbit) is chosen by a setting of its own.

## Notes

The «Server list on Home» switch (K42, B-0605) already chooses a Home look, and the first-run stepper
(B-0611) asks for one, so the new choice and that switch may be one setting of three (Mascot, Orbit,
Server list) or two settings; the designer draws both for the person to pick. K42 rejected «Mascot /
List» segments only because Reduce motion showed the Orbit in the mascot's place, which this card ends.

## Card
Goal: Under Reduce motion the mascot stands still in every state, as the logo does; the mascot or the
Orbit on Home is chosen in Settings, not by the mode.
Out of scope: the Play button's own motion (B-0619); the TV's focus; any other change to the mode.
Domains: design first (this card's round): a still mascot per state (idle, connecting, connected,
error, no servers) whose state reads without motion, on every shell where the mascot stands (F4, K9,
K33/TV1–TV6, K36); K40 rewritten — the mode stills the logo and the mascot and swaps nothing; the
setting in Settings › Interface (K14) drawn two ways side by side: (A) one choice of three — Mascot,
Orbit, Server list — where the list exists, and of two elsewhere; (B) a choice of Mascot / Orbit beside
the «Server list on Home» switch. The Orbit outside Reduce motion: as it is unless the designer
proposes motion for it. Then data (the stored choice), app-ui and copy, as a card of their own after
the person picks.
Contract: none yet.
Design: K40, K14, K42, F4, K9, K33; the pages win where they disagree.
Copy: the setting's label and options; Reduce motion's description («Still logo, power button instead
of the mascot» today) — after the design.
Flows: none yet.
Done when: the frames exist on the pages with ids, the two variants of the setting stand side by side
on a comparison the person can open, K40's rules say what the mode does now, and the design index is
regenerated.
Base: oss at a2fc84de5
