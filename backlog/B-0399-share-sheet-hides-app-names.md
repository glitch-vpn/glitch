# B-0399: Share opens a sheet where the user chooses to hide app names

Domain: app-ui, vpn, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-14, the person
Related: B-0140, B-0073, B-0339
Milestone: B-0401 (M9)

## What happens

Share in the logs (K23), the Routing Inspector (K24) and a record's details (K25) hands the redacted text
straight to the system's share sheet. `RecordRedactor` always masks the app and process names (the
package or executable a per-app rule names) in what leaves the device; the screens show them as they are.

## What should happen

The person, 2026-11-14: Share opens a sheet (the phone) or drawer (the desktop) holding a preview of exactly
what will leave — line numbers and syntax highlighting, in the field the add-config flow parses a pasted
config in (B-0339) — a «Hide app names» switch, off by default and not remembered between shares, and
Copy beside Share. With the switch on, app and process names are masked as today; off, they leave as the
screen shows them. Every other redaction of `RecordRedactor` stays whatever the switch says
(`docs/map/vpn.md`, B-0140). The preview follows the switch as it is flipped.

## How to see it

Desktop and phone: Logs or Routing Inspector → Share; a record's details → Share.

## Evidence

`lib/data/vpn/record_redaction.dart` (`RecordRedactor.log`, `.connection`), `shareText`,
`connectionsShareText`; M7's frames K23–K25.

## Notes

The design draws the sheet and the drawer first (F6, F12; the field B-0339 builds), then the copy. Open:
whether a record's Copy JSON (K25) goes through the same sheet or stays a direct copy, masked as today.

## Done

aa6459b0 (the redactor keeps app names when its caller asks; every other redaction acts either way), 3134cb80
and 8dc1d7b7 (K31 over Logs and the Routing Inspector: the switch off at every opening, the preview in
`GlitchConfigPreview`, Copy and Share of exactly the preview), 1d01ca58 (the editor's three-line floor
named once). A record's Copy JSON (K25) is unchanged: whether it goes through the sheet is open.
