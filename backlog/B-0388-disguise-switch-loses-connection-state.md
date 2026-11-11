# B-0388: After switching the disguise, the reopened app shows the VPN as off while it runs

Domain: platform, app-ui
Kind: defect
Weight: blocks a release
Found: 2026-11-11, the person, on d3c7fce1 (debug build at oss ~e95bc245)
Related: B-0378, B-0032, B-0377

## What happens

With the tunnel up, switching the disguise (Settings › Mimic, B-0378's confirmation) closes the app and the
VPN keeps running, as the confirmation says. Opened again from the new launcher entry, the home shows
the VPN as disconnected: the app does not reattach to the running session.

## What should happen

Reopened from any launcher entry, the app reattaches to the running session as it does after an ordinary
close (AF-02/reattach): the home shows Connected, the same server and the running timer.
