# B-0444: Split tunnelling's apps have no icons on the desktop

Domain: platform, app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-14, the person's walk of the desktop app (M9, B-0401)
Related: B-0401

## What happens

On Windows the split tunnelling list and the app picker show programs without their icons.

## What should happen

Each program shows its own icon, as an app does on the phone.

## How to see it

Windows, Settings, Routing, a group, Split tunnelling, Choose processes.

## Evidence

The person's report, 2026-11-14.

## Notes

## Done

Plugin v0.2.19 (pinned in c2bab28e): Start Menu shortcut targets are expanded so their icons resolve, dead shortcuts are skipped, the app's own executable is left out; B-0447 leaves out the other build. Icons walked at d653cd77, the exclusion on the M9 walk at 379b6def (phone and Windows, 2026-11-14).
