# B-0399: Share opens a sheet where the user chooses to hide app names

Domain: app-ui, vpn, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-14, the person
Related: B-0140, B-0073

## What happens

Share in the logs (K23), the Routing Inspector (K24) and a record's details (K25) hands the redacted text
straight to the system's share sheet. `RecordRedactor` always masks the app and process names (the
package or executable a per-app rule names) in what leaves the device; the screens show them as they are.

## What should happen

The person, 2026-11-14: Share opens a sheet first, with a «Hide app names» switch, then the share. With it
on, app and process names are masked as today; with it off they leave as the screen shows them. Every
other redaction of `RecordRedactor` stays whatever the switch says (`docs/map/vpn.md`, B-0140).

## How to see it

Desktop and phone: Logs or Routing Inspector → Share; a record's details → Share.

## Evidence

`lib/data/vpn/record_redaction.dart` (`RecordRedactor.log`, `.connection`), `shareText`,
`connectionsShareText`; M7's frames K23–K25.

## Notes

The design draws the sheet first (F6 on the phone, its desktop container), then the copy. To settle with
the person before building: the switch's default (proposed: on, so nothing changes for a user who does not
look), whether it is remembered between shares (proposed: yes, in memory for the session like the log
level, or stored), and whether Copy JSON asks too (proposed: no — it copies one record the user is looking
at, masked as today).
