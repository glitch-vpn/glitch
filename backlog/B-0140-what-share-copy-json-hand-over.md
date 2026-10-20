# B-0140: What Share and Copy JSON hand over is redacted by construction

Domain: vpn, app-ui
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0063
Milestone: B-0073 (M7)
Depends on: B-0093
Size: M

## What happens

Nothing redacts a log line or a connection record the app hands off the device.

## What should happen

The app's redactor runs over typed records before the string is built (`docs/map/app-ui.md`, *Connection
info, logs and the inspector*); the share dependency is licence-checked. The security reviewer checks it
against real core lines, since a line can carry an identifier from a config link.
