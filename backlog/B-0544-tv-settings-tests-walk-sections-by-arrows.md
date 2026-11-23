# B-0544: TV settings tests reach a section by a fixed run of arrow presses

Domain: app-ui, repo
Kind: debt
Weight: costs a little
Found: 2026-11-24, the style review of TV slice 16 (B-0469)
Related: B-0469

## What happens

The TV settings harness, `test/support/tv_split_tunneling_host.dart` and nine golden frames each reach a
section of the lead by pressing ↓ a counted number of times, so the lead's order is written out again in
each. Adding Connection meant editing all of them.

## What should happen

One helper walks to a section by its `TvSettingsSection` value, reading the order from
`TvSettingsSection.values`, and every test uses it.
