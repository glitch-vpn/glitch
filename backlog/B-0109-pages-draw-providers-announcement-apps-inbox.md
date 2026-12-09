# B-0109: The pages draw a provider's announcement in the app's inbox, and its switch in Settings

Domain: design
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0085, B-0134
Milestone: B-0069 (M3)
Depends on: nothing
Size: S

## What happens

F8 draws an inbox card, but no app frame shows a provider's announcement, and Settings has no place for
the per-provider switch.

## What should happen

The pages draw F8's inbox in each shell and on the phone holding a provider's announcement, marked as
the provider's, and the switch's row in Settings. It goes to the design through the coordinator
(`docs/map/design.md`).

## Card
Goal: The pages draw a provider's announcement in the app's notification centre on each shell and the phone, marked as the provider's, with the per-provider switch's row in Settings; they settle how long an announcement may be (B-0325) and draw the two missing keyboard focus rings (B-0300).
Out of scope: any Dart; the published pages; copy beyond English placeholders quoted as the frames need them (the copywriter writes the strings later).
Domains: design (`design/`), and the design index.
Contract: none.
Design: F8 is the inbox card on the UI-kit; the frames go on «Cross-platform app» beside flow N, the switch's row in the settings card that owns notifications. B-0325: draw the longest announcement the inbox holds without a scroll inside the card and state its character budget on the card. B-0300: the keyboard ring of an interface-scale stop (not the whole column) and of a selected outbound segment whose fill is the ring's blue.
Copy: none (English placeholders only).
Flows: none.
Done when: the new frames render from disk (`tool/design/README.md`), each checked against the design-system skill's «Review rules»; `python -I tool/design/design_index.py` run and the index committed; a short list of the new frame ids and the budget for B-0325.
Base: oss at 17cce4e9
