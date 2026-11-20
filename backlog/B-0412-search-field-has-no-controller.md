# B-0412: Clearing the shared search field means rebuilding it

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-11-14, M9's B-0345
Related: B-0345

## What happens

The shared search field takes no controller, so «clear the search» after a pick (the process picker's «Use
<name>», `add_rule_wizard.dart`, `split_tunneling_panel.dart`) is done by giving the field a new key.

## What should happen

`GlitchSearchField` takes a controller (or exposes a clear), and the pickers clear it through that.

## Done, 2026-11-20

The shared search takes a controller. Clearing empties the text and tells the list, and the caret stays in the field. Add rule and split tunneling clear through it. 8b8f2340, caret put back in b2e96673. On Windows, Use on both screens left the search empty and the next character in that field. Browse opens the system file dialog and was not walked.

## Cost

The coordinating session made the change. Style review's four notes are fixed with it: both Browse tests say why the field must stay, the unfocused pump settles, and the clear comment no longer restates its signature. Domain review's blocking finding, a tap outside the field dropping the caret before the clear, is fixed by putting the caret back. The Windows walk of Use passed on b2e96673.
