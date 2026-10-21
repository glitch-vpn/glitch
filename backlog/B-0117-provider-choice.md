# B-0117: The provider choice

Domain: app-ui, data
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0071 (M5)
Depends on: B-0107, B-0115, B-0004, B-0007
Size: M

## What happens

Home lists every provider's card with its servers inline (`_Groups`).

## What should happen

K10 in a drawer or sheet: a search across servers, Auto, providers by last use (B-0004), each with the
one fact K10 picks (B-0007) (SS3, SM3).

## Evidence

2026-10-21, the review of B-0105: `provider_card.dart:396` `_Actions` and `:526` `_LayoutToggle` still draw their own buttons, not F1.

2026-10-21, the review of B-0108: `home_screen.dart` `_serverMenu` and `_groupMenu` delete straight from the menu; F18 says a danger item opens an F13 dialog and nothing is deleted from the menu itself.

2026-10-21: `provider_card_renaming.png` draws the rename field unfocused (strong-muted ring, no caret) where K10/K11 `RowRename` draws it focused and `InlineNameField` asks for autofocus; check live whether the focus lands.
