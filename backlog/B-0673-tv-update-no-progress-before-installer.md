# B-0673: On the TV the update shows no progress for minutes between the download and the installer

Domain: app-ui, platform
Kind: defect
Weight: cosmetic
Found: 2026-12-06, the walk `AF-02/self-update-reconnect` on the Mi TV Stick, B-0149
Related: B-0149

## What happens
After «147 МБ / 147 МБ» the TV showed nothing new for about four minutes before Android's installer dialog: the
SHA-256 check and the hand-off to `PackageInstaller` on the stick's slow CPU, with no state on screen. Android's installer
dialog on the TV then showed no D-pad focus; whether a remote can confirm it is unchecked (the walk tapped it over adb).

## What should happen
The window names the step it is in (checking, installing) while it lasts. The installer dialog's remote confirmation is
checked with a remote by the person.

## How to see it
Stick, an in-app update of about 150 MB: watch the window after the download completes.

## Evidence
`stick-run1-logcat.txt` and screenshots `t0`–`t12` in the session scratchpad's `selfupdate/`.
