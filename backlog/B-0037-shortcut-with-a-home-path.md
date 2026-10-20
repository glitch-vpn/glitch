# B-0037: A tracked Windows shortcut names a developer's home directory

Domain: platform, repo
Kind: defect
Weight: gets in the way
Found: 2026-10-20, the restructure, `android/app/glitch_vpn.lnk`
Milestone: B-0076 (M10)
Size: S

## What happens

`android/app/glitch_vpn.lnk`, tracked since the project's rename (`62857a7`), is a Windows shortcut
whose target is `C:\Users\<developer>\projects\Glitch-VPN\glitch_android`. It is no part of the
Android build, and it puts one machine's home directory into a public repository.

## What should happen

The file is deleted in its own commit. History keeps it, which the person decides about before the
repository goes public.

## How to see it

`strings android/app/glitch_vpn.lnk`.
