# B-0241: With the keyboard open, the phone's floating bar covers the rule value field

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the phone walk of B-0087, Settings › Routing › My rules, adding a rule
Related: none
Milestone: B-0401 (M9)

## What happens

On the phone the floating navigation pill stays above the keyboard and covers the rule's value field
while it is typed into.

## What should happen

The pill hides while the keyboard is up, or the page scrolls the focused field above it.

## Evidence

Screenshot `26` in the walk's scratch folder (not kept in the repository).

## Done

The rebased fd81d4a8: the shell builds no floating bar on the phone while the keyboard is up
(`viewInsets.bottom > 0`) and brings it back when the keyboard goes; the pages draw nothing for the bar
over a keyboard, so the card's first option. Not walked with a real keyboard.
