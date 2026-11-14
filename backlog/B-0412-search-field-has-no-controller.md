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
