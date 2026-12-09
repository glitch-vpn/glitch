# B-0354: Choose the language in a sheet or drawer

Domain: design
Kind: idea
Weight: cosmetic
Found: 2026-11-05, requested by the person
Related: none

## What happens

K14 draws a desktop dropdown and an expanding phone row for Language. The extension opens a sheet.

## What should happen

Language opens the existing F6 sheet on phones and F12 drawer in both desktop modes. Choosing a
language applies it and closes the container; dismissing it keeps the current choice.

## Card

Goal: Align the app's language selection design with the extension's container pattern and serve the design locally.
Out of scope: Flutter implementation and changes to the extension.
Domains: design — K13, K14 and the Settings flow.
Contract: none
Design: K13/K14 entry rows; NS8 and NP18 use F12 (536 wide, 504 body); NM27 uses F6 without a close button. Existing F18 choice items are 48 high on phones and 32 on desktop. The pages win.
Copy: none; reuse Language and the six existing native language names.
Flows: Settings flow N, General and phone Interface; no runtime app flows.
Done when: The page renders all three language-selection frames without errors; screenshots show the existing containers and six choices; the design index is regenerated and area coverage is checked.
Base: oss at 47e97cc766fc4f0e7b53dad938ab9ee3e5fab17e

## Done

The commit containing this card updates K13/K14, adds NS8/NP18/NM27 to flow N, and regenerates the
design index. The existing loopback server serves the updated design. Screenshots at 2x cover the
phone sheet, both desktop drawers, the General entry row and K14. The whole-page probe finds all
181 cards and frames, with no missing icons, separator glyphs or horizontal overflow. Area coverage
passes. Flutter behavior and golden images are outside this design-only change.

## Cost

The coordinator changed the design. One style-reviewer found a redundant comment, which was removed.
Agent usage counters are not exposed in this session.
