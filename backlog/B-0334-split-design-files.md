# B-0334: The design pages' largest files are too big to work in

Domain: design
Kind: debt
Weight: gets in the way
Found: 2026-11-04, the person's question whether agents cope with the design files
Related: B-0333
Milestone: B-0072 (M6)

## What happens

`design/cross-platform/kit-settings.jsx` holds every settings card (K14–K19, K21 and more) in 3185 lines,
159 KB; `Cross-platform app.dc.html` holds every flow's step text in a few very long lines; «UI-kit -
Design System.dc.html» is 728 KB in 524 lines, its F cards inlined as rendered markup with lines up to
77 000 characters. An agent changing one card reads tens of thousands of tokens around it.

## What should happen

The person, 2026-11-04: split them. First `kit-settings.jsx` into one file per card, and each flow's step
text into a data file of its own, loaded by the page as the jsx files are; then, as its own pass, the
UI-kit's F cards as jsx components in files. Every page renders pixel-identical before and after, checked
by screenshots of every card and frame in both themes, and the project still loads in Claude Design (the
pages list the files they import). `docs/map/design.md`, the `glitch-design-system` skill and
`tool/design/cards/` follow the new paths.

## Done

Pass 1: c0da5589, ff41034a (settings split by card, flow texts in `flow-*.js`, the design index). Pass 2: 0068110e (UI-kit cards as jsx in `design/ui-kit/`). 312 + 108 screenshots pixel-identical before and after.
