# B-0568: The Routing Inspector shows nothing on the TV

Domain: app-ui, vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-24, the person, testing on the Mi TV Stick and the phone
Related: B-0469, B-0473

## What happens

On the TV the Routing Inspector stays empty, so its connections cannot be sent to a phone either. Logs and diagnostics work.

## What should happen

The Inspector lists the TV's connections as it does on the phone, or says why it cannot.

## How to see it

The stick: connect, open some sites in TV Bro, then Info › Routing Inspector.

## Cause, 2026-11-25

Measured on the stick at oss d82dd9a7 (32-bit debug build, the Glitch VPN subscription over xray). The
Inspector works: with its screen open, requests made while the app stays in front list at once
(`example.com:80 … tun proxy-0`). It is empty in the person's flow because `InspectorController` turns
the core's inspector off on `onHide` and on again on `onShow`, and does not seed from `recentConnections`
(`docs/map/app-ui.md`: it «cannot be left running in the background»). The TV shows one app at a time,
so traffic made in TV Bro is never captured: switching to TV Bro hides the app, and opening the
Inspector after browsing shows «No connections». The phone avoids it only by traffic made in the app or
by split screen (inferred, not walked).

Waiting on the person, with these options:
- (a) On the TV only, keep the core's inspector on while connected, in the background too, into a
  bounded buffer the screen shows when opened, cleared by Clear and on disconnect. A TV has no battery,
  which was half the reason for the rule; what is captured stays on the device.
- (b) Keep the rule and say on the empty state that the list fills only while the screen is open (a
  frame and copy).
- (c) Close it as by design and write the limit into `docs/map/app-ui.md`.

## Decided, 2026-11-25 (the person)

Option (a), made wider: a recording that runs in the background for 5 minutes into a 2000-entry buffer,
on the phone, the desktop and the TV alike. That work is B-0577; this card closes into it.

