# B-0446: A process rule for a program not in the installed list has no icon on Windows

Domain: app-ui, platform
Kind: defect
Weight: cosmetic
Found: 2026-11-14, the B-0444/B-0445 plugin agent, `lib/features/settings/application/split_tunneling_controller.dart` (held rows use `iconKey: value`)
Related: B-0444

## What happens

Split tunnelling on Windows: a process the group already holds that is not among the installed
programs (`Despotism3k.exe`, typed or kept from an earlier list) is known by its executable's name only,
so no icon lookup is possible and its row keeps the placeholder disc.

## What should happen

Where the program can be found — running now, or on the paths the installed list already reads — its
row shows its own icon; only a program the machine does not have keeps the placeholder.

## How to see it

Windows, Settings, Routing, a group, Split tunnelling: a held process absent from Choose processes'
Installed tab.

## Evidence

The plugin agent's report, 2026-11-14.

## Notes

The installed list's keys are full paths (the plugin's `appIcons` reads them); a held rule stores the
basename the core matches on.
