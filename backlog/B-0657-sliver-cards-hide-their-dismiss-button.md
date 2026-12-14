# B-0657: A screen reader may not reach a card's dismiss button in a sliver list

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-04, B-0651 (d) notification centre builder, `lib/features/notifications/presentation/notice_list.dart`
Related: B-0651, B-0713

## What happens
A card built from `GlitchFocusGroup` inside a `SliverList` merges its × button into the card's own semantics label:
a screen reader reads the card as one node and offers no separate dismiss action. The notification centre's list
was fixed by wrapping each card in `Semantics(explicitChildNodes: true)`. Other sliver lists of such cards may lose
their trailing buttons the same way.

## What should happen
Every button inside a card is its own node a screen reader can reach and activate.

## How to see it
Find the sliver lists whose children are `GlitchFocusGroup` cards with buttons (`grep -rn "SliverList" lib`), and in
a widget test read `tester.getSemantics` of a card: its trailing button should appear as a child node with a tap
action, not folded into the card's label. Or walk them with TalkBack on the phone.

## Evidence
The centre's fix and its semantics test are on the B-0651 (d) centre branch (`notice_list.dart`).

## Notes
Not checked beyond the centre. A shared fix in `GlitchFocusGroup` (or the card component) would be the one place.

## Done, 2026-12-05
70f0f8b5: `GlitchInboxCard` is its own semantics boundary on the phone and the desktop (Dismiss, the action and Unread
stay separate nodes), and on the TV the focused row reads the card's text while the action stays its own control; the
notification centre and the TV history were the only sliver lists holding such cards. Built by Cursor's Grok (three
rounds), reviewed by Gemini.
