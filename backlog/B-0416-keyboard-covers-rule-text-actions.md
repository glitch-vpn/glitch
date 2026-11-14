# B-0416: The keyboard covers Cancel and Save under the rules' text editor on the phone

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-14, M9's walk on the phone
Related: B-0344, B-0241
Milestone: B-0401 (M9)

## What happens

Settings → Routing (Advanced) → a group's rules in Text: with the keyboard up, Cancel and Save sit under it; only
the top edge of Save shows.

## What should happen

The editor's actions stay above the keyboard (the page scrolls them into view, or the editor shrinks), as a field
and its actions do elsewhere.

## Done

The rebased 13e2257c: while the editor has focus, a keyboard change scrolls Cancel and Save into view.
