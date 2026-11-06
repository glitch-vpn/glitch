# B-0367: Share's copy and share buttons sit on the field's label line, and the field is named for what it holds

Domain: app-ui, design, copy
Kind: defect
Weight: gets in the way
Found: 2026-11-06, the person's walk of the phone build; `lib/features/home/presentation/share_server.dart`
Related: B-0366

## What happens

K29's value row puts the copy and share icon buttons beside the text, so the text is a narrower column
than the container's. The row is named «Link», also for a server whose text is a config, such as an
AmneziaWG one.

## What should happen

The two buttons stand at the right end of the label line, above the text, and the text takes the full
width. The row is named «Config» where the stored text is a config and «Link» where it is a link.

## How to see it

Share any server from the phone's sheet (K29), then an AmneziaWG one.

## Evidence

- `GlitchSettingsValueRow` (`lib/core/ui/glitch_settings_group.dart`) lays `actions` in the same `Row`
  as the label and value column. The same row is used by `subscription_details_body.dart`,
  `link_confirm.dart`, `subscription_move.dart` and `address_rows.dart`; which of them pass `actions`
  was not checked, and a change to the shared row reaches each that does.
- The label is `serverSelection.shareRows.link` in the six locales.

## Notes

The pages draw K29, so the placement goes to design first (`docs/map/design.md`). Where the label line
gets the buttons, its height has to hold an icon button, which is taller than the `label-s` text. Which
protocols store a config, not a link, is the parser's to say (`lib/data/sources/`); the AmneziaWG one
does. «Config» is a new string in the six locales, through the `copywriter`.
