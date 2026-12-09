# B-0447: The pickers list Glitch VPN's other build and its own process

Domain: app-ui, platform
Kind: defect
Weight: gets in the way
Found: 2026-11-14, the M9 walk at d2ca2b6a
Related: B-0445, B-0444, B-0432

## What happens

The person asked that the app never appear in its own pickers. The plugin leaves out only the running
build's own package (Android) or executable (Windows, the installed list only), so:

- the phone's debug build lists the release build `app.glitch.vpn` (Choose apps, search «glitch»);
- Windows lists the installed `glitch_vpn.exe` under Installed, and the Running tab lists the running
  `glitch.exe` itself;
- in the desktop rule drawer, the «Choose processes» step's list sits in a short box in the drawer's
  upper half with «Browse…» under it and the rest empty, while the Split tunneling drawer's list fills
  its height.

## What should happen

No build of Glitch VPN appears in any app or process picker, on either platform, in either tab: the
Android packages `app.glitch.vpn` and `app.glitch.vpn.debug`, and the Windows executables `glitch.exe`
and `glitch_vpn.exe`. A rule the person already holds for one of them still shows as held. The process
step's list fills the drawer as the Split tunneling drawer's does.

## How to see it

Phone with both builds: Split tunnelling, Choose apps, search «glitch». Windows with the installed app:
Choose processes, Installed and Running. The rule drawer: Add rule, type process, Choose processes.

## Evidence

The walk's report and its screenshots `p_adv_vpn.png`, `w_processes2.png`, `w_split.png` in the
session scratchpad's `B-0401-qa/`.

## Notes

The product's own identifiers are the app's to know (`android/app/build.gradle.kts` applicationId and
its `.debug` suffix; the Windows binary names from `windows/CMakeLists.txt` and the installer), so the
filter belongs in the app over what the plugin returns, in one place for both lists and both tabs.

## Done

38adc9e2..c7088ab0: no build of the app is listed in any picker on either platform or tab, a held rule still shows; the rule drawer's process step fills the drawer. Walked on the M9 walk at 56f14be9 (phone and Windows, 2026-11-14).

The person, 2026-11-14: the process picker's typed entry («Use glitch.exe») stays: it is a deliberate entry.
